"""Shared engine for the daily H200 best-practice checks on DCC and NCShare.

Not run directly. Each cluster has a small script that defines a config dict
and calls main(cfg):

  DCC      slurm/dcc/dcc_h200/h200_monitor.py
  NCShare  slurm/ncshare/h200_monitor.py

Each check looks back over a rolling window (default 7 days) and flags users
whose jobs repeatedly show one of the patterns in the cluster's Best Practices
docs. A user is only flagged if a matching job ended in the last 24 h, so
someone who has already fixed their workflow is not emailed again. After an
email, the same pattern for the same user is suppressed for --cooldown days.

Idle interactive sessions (Open OnDemand apps and srun --pty shells) are
checked from the GPU usage Slurm records for each step, so a session is only
seen after it ends. Low GPU utilization of batch jobs is not checked here. The
send_gpu_eff_email scripts cover it.

Config keys (see the cluster scripts for values):
  cluster            name used in the email, e.g., "DCC"
  description        argparse description
  partitions         GPU partitions to read
  high_prio          partitions whose starts can preempt jobs in `preemptible`
  preemptible        partition whose jobs are preempted and requeued
  preemptible_label  how the email names that partition's jobs
  cpu_per_gpu_max    CPU and memory per GPU above which a request is flagged
  mem_per_gpu_max_gb
  thresholds         overrides for DEFAULT_T
  advice             {pattern: (heading, what to do, docs anchor)}
  policy_url         docs page the anchors belong to
  get_emails         function(list of users) -> {user: address}
  mail_cmd           sendmail-compatible command, without -f and recipients
  from_name, from_addr, cc, help_email, signature
  out_dir            report, state and email copies when run with --send

Stdlib only, so it runs under the system /usr/bin/python3 from cron.
"""

import argparse
import collections
import datetime as dt
import json
import os
import pwd
import re
import socket
import statistics
import subprocess
import sys
from email.message import EmailMessage
from email.utils import formatdate, make_msgid

# Thresholds are per user over the lookback window. They are plain counts, not
# shares of a user's jobs, because each disruptive job costs the same however
# many other jobs the user ran. Calibrated on DCC data from Nov-Dec 2026 to
# flag about 1-4 users per pattern per week.
DEFAULT_T = {
    "short_secs": 300,  # "runs under five minutes" from the policy
    "short_min": 200,  # short completed jobs. A count, not a share: the cost is per job start
    "preempt_min": 10,  # preemptible jobs preempted by the user's short high-prio jobs
    "fail_min": 50,  # FAILED/OUT_OF_MEMORY jobs
    "cancel_min": 20,  # jobs the user cancelled within short_secs of starting
    "restart_min": 5,  # attempts of one preemptible job without completing
    "restart_gpu_hours": 8,  # GPU-hours spent on those attempts
    "timeout_min": 10,  # TIMEOUT jobs
    "walltime_jobs": 50,  # completed jobs ...
    "walltime_ratio": 0.05,  # ... with median elapsed/timelimit below this
    "oversize_min": 3,  # jobs above cpu_per_gpu_max or mem_per_gpu_max_gb
    "nogpu_min": 1,  # jobs on GPU partitions that requested no GPU
    "mem_req_gb": 128,  # memory check covers jobs requesting at least this ...
    "mem_elapsed": 1800,  # ... that ran at least this long (s), so they reached peak
    "mem_used_frac": 0.2,  # peak memory below this share of the request
    "mem_min": 20,  # such jobs
    "idle_gpu_hours": 8,  # GPU-hours held by interactive sessions with no GPU activity
}

# Job names of interactive sessions. Open OnDemand apps are named
# sys/dashboard/sys/<app>/..., and srun --pty shells take the shell's name.
OOD_PREFIX = "sys/dashboard/"
SHELL_NAMES = {"bash", "sh", "zsh", "tcsh", "interactive"}

EVIDENCE_MAX = 10

FIELDS = [
    "JobIDRaw",
    "JobID",
    "User",
    "Account",
    "Partition",
    "State",
    "ExitCode",
    "Start",
    "End",
    "ElapsedRaw",
    "TimelimitRaw",
    "AllocTRES",
    "NodeList",
    "TRESUsageInTot",
    "JobName",
]


def run(cmd):
    return subprocess.run(cmd, check=True, capture_output=True, text=True).stdout


def parse_time(s):
    try:
        return dt.datetime.fromisoformat(s)
    except ValueError:
        return None


def expand_hosts(nodelist):
    """dcc-x-[1,3-4],dcc-y-9 -> {dcc-x-1, dcc-x-3, dcc-x-4, dcc-y-9}"""
    out = set()
    for m in re.finditer(r"([^,\[]+)(?:\[([^\]]+)\])?", nodelist):
        prefix, rng = m.group(1), m.group(2)
        if not rng:
            out.add(prefix)
            continue
        for part in rng.split(","):
            if "-" in part:
                a, b = part.split("-")
                out.update(f"{prefix}{i:0{len(a)}d}" for i in range(int(a), int(b) + 1))
            else:
                out.add(prefix + part)
    return out


def mem_gb(s):
    m = re.search(r"mem=([\d.]+)([KMGT])", s)
    return (
        float(m.group(1)) * {"K": 2**-20, "M": 2**-10, "G": 1, "T": 1024}[m.group(2)]
        if m
        else None
    )


def tres(alloc):
    """Return (cpus, mem_gb, gpus) from an AllocTRES string."""

    def num(pat):
        m = re.search(pat, alloc)
        return m.group(1) if m else None

    cpu = int(num(r"cpu=(\d+)") or 0)
    gpu = int(num(r"gres/gpu=(\d+)") or 0)
    return cpu, mem_gb(alloc) or 0.0, gpu


def load_jobs(start, end, partitions):
    """Allocation rows, one per attempt (-D). Steps are read for two things.

    Peak memory: the largest per-step total over the job's steps. With
    jobacct_gather/cgroup this can include page cache, so it errs high and the
    memory check errs toward not flagging.

    GPU use: whether any step recorded nonzero gres/gpuutil or gres/gpumem.
    Slurm records one value per task, so this can't tell a session that never
    used its GPU from one that stopped using it before the end. Steps without
    these fields leave that run's GPU use unknown (None), never idle. sacct
    lists each run's steps right after the run's own row, so GPU use is kept
    per run of a requeued job.
    """
    out = run(
        [
            "sacct",
            "-a",
            "-D",
            "-P",
            "-n",
            "-S",
            start.strftime("%Y-%m-%dT%H:%M:%S"),
            "-E",
            end.strftime("%Y-%m-%dT%H:%M:%S"),
            "-r",
            ",".join(partitions),
            "--format=" + ",".join(FIELDS),
        ]
    )
    jobs, peak = [], {}
    for line in out.splitlines():
        f = line.split("|")
        if len(f) < len(FIELDS):
            continue
        r = dict(zip(FIELDS, f))
        if "." in r["JobIDRaw"]:
            jid, step = r["JobIDRaw"].split(".", 1)
            usage = r["TRESUsageInTot"]
            used = mem_gb(usage)
            if used:
                peak[jid] = max(peak.get(jid, 0.0), used)
            if step != "extern":
                util = re.search(r"gres/gpuutil=(\d+)", usage)
                gmem = re.search(r"gres/gpumem=(\d+)", usage)
                if util and gmem:
                    busy = int(util.group(1)) > 0 or int(gmem.group(1)) > 0
                else:
                    busy = None
                # Any busy step makes the run busy; otherwise one step
                # without data leaves it unknown.
                if jobs and jobs[-1]["JobIDRaw"] == jid:
                    jobs[-1]["_steps_busy"].append(busy)
            continue
        r["state"] = r["State"].split()[0]
        r["elapsed"] = int(r["ElapsedRaw"] or 0)
        r["limit_min"] = int(r["TimelimitRaw"]) if r["TimelimitRaw"].isdigit() else None
        r["start"] = parse_time(r["Start"])
        r["end"] = parse_time(r["End"])
        r["cpus"], r["mem_gb"], r["gpus"] = tres(r["AllocTRES"])
        r["_steps_busy"] = []
        jobs.append(r)
    for r in jobs:
        # Missing metrics stay None, never 0, as the policy requires.
        r["peak_gb"] = peak.get(r["JobIDRaw"])
        busy = r.pop("_steps_busy")
        if True in busy:
            r["gpu_used"] = True
        elif not busy or None in busy:
            r["gpu_used"] = None
        else:
            r["gpu_used"] = False
    return jobs


def uid_of(user, cache={}):
    if user not in cache:
        try:
            cache[user] = str(pwd.getpwnam(user).pw_uid)
        except KeyError:
            cache[user] = None
    return cache[user]


EV_HEADER = f"{'JobID':<16} {'Partition':<15} {'State':<13} {'Last run':>8} {'Limit':>8}"


def ev(r, extra=""):
    """One evidence line for a job."""
    mins = r["elapsed"] / 60
    lim = f"{r['limit_min']}m" if r["limit_min"] is not None else "?"
    return (
        f"{r['JobID']:<16} {r['Partition']:<15} {r['state']:<13} "
        f"{mins:7.1f}m {lim:>8}  {extra}"
    ).rstrip()


def session_name(r):
    """Short name of an interactive session, or None for a batch job."""
    name = r["JobName"]
    if name.startswith(OOD_PREFIX):
        app = name[len(OOD_PREFIX) :].split("/")
        return "OnDemand " + (app[1] if app[0] == "sys" and len(app) > 1 else app[0])
    if name in SHELL_NAMES:
        return "srun shell"
    return None


def count(n, noun):
    return f"{n} {noun}" if n == 1 else f"{n} {noun}s"


def one_per_job(rows):
    """Keep the latest attempt of each job. Request-based patterns count jobs,
    not the attempts of a requeued job, which all carry the same request."""
    latest = {}
    for r in rows:
        k = r["JobIDRaw"]
        if k not in latest or (r["end"] or dt.datetime.max) > (
            latest[k]["end"] or dt.datetime.max
        ):
            latest[k] = r
    return list(latest.values())


def used_mem(r):
    if not r["peak_gb"]:
        return ""
    return ", used <1G" if r["peak_gb"] < 1 else f", used {r['peak_gb']:.0f}G"


def analyze(jobs, now, cfg):
    """Return {user: {pattern: (summary, [evidence lines], total hits)}}."""
    T = {**DEFAULT_T, **cfg.get("thresholds", {})}
    cpu_max, mem_max = cfg["cpu_per_gpu_max"], cfg["mem_per_gpu_max_gb"]
    label = cfg["preemptible_label"]
    recent_cut = now - dt.timedelta(hours=24)
    is_recent = lambda r: r["end"] is not None and r["end"] >= recent_cut

    started = [r for r in jobs if r["start"] and r["elapsed"] > 0]
    by_user = collections.defaultdict(list)
    for r in started:
        by_user[r["User"]].append(r)

    flags = collections.defaultdict(dict)

    def flag(user, pattern, summary, hits, extra=lambda r: ""):
        if not any(is_recent(r) for r in hits):
            return
        hits = sorted(hits, key=lambda r: r["end"] or now, reverse=True)
        flags[user][pattern] = (
            summary,
            [ev(r, extra(r)) for r in hits[:EVIDENCE_MAX]],
            len(hits),
        )

    for user, rs in by_user.items():
        n = len(rs)

        short = [
            r
            for r in rs
            if r["state"] == "COMPLETED" and r["elapsed"] < T["short_secs"]
        ]
        if len(short) >= T["short_min"]:
            flag(
                user,
                "short_runs",
                f"{len(short)} of {n} started jobs completed in under 5 minutes",
                short,
            )

        # NODE_FAIL is excluded: that is the node's fault, not the user's.
        fails = [r for r in rs if r["state"] in ("FAILED", "OUT_OF_MEMORY")]
        if len(fails) >= T["fail_min"]:
            flag(
                user,
                "failures",
                f"{len(fails)} of {n} started jobs failed",
                fails,
                lambda r: f"exit {r['ExitCode']}",
            )

        # Start-and-cancel cycles: cancels by the job owner within minutes of
        # the start. Admin cancels and maintenance are excluded, and so are
        # jobs stopped after running a while, which release a GPU no longer
        # needed.
        uid = uid_of(user)
        canc = [
            r
            for r in rs
            if r["state"] == "CANCELLED"
            and r["elapsed"] < T["short_secs"]
            and uid
            and r["State"].endswith(f"by {uid}")
        ]
        if len(canc) >= T["cancel_min"]:
            flag(
                user,
                "cancellations",
                f"{len(canc)} jobs were cancelled within 5 minutes of starting",
                canc,
            )

        tos = [r for r in rs if r["state"] == "TIMEOUT"]
        if len(tos) >= T["timeout_min"]:
            flag(
                user,
                "timeouts",
                f"{len(tos)} of {n} started jobs hit their time limit",
                tos,
            )

        done = [r for r in rs if r["state"] == "COMPLETED" and r["limit_min"]]
        if len(done) >= T["walltime_jobs"]:
            ratios = [r["elapsed"] / 60 / r["limit_min"] for r in done]
            med = statistics.median(ratios)
            if med < T["walltime_ratio"]:
                med_run = statistics.median(r["elapsed"] for r in done) / 60
                med_lim = statistics.median(r["limit_min"] for r in done)
                over = [
                    r
                    for r in done
                    if r["elapsed"] / 60 / r["limit_min"] < T["walltime_ratio"]
                ]
                flag(
                    user,
                    "walltime",
                    f"{len(done)} completed jobs: median runtime {med_run:.1f} min "
                    f"against a median limit of {med_lim / 60:.1f} h "
                    f"({100 * med:.2f}% of the limit used)",
                    over,
                )

        big = [
            r
            for r in one_per_job(rs)
            if r["gpus"]
            and (r["cpus"] / r["gpus"] > cpu_max or r["mem_gb"] / r["gpus"] > mem_max)
        ]
        if len(big) >= T["oversize_min"]:
            flag(
                user,
                "oversized",
                f"{len(big)} jobs requested more than {cpu_max} CPUs or "
                f"{mem_max} GB per GPU",
                big,
                lambda r: f"{r['cpus']} cpu, {r['mem_gb']:.0f}G, {r['gpus']} gpu"
                + used_mem(r),
            )

        measured = one_per_job(
            [
                r
                for r in rs
                if r["elapsed"] >= T["mem_elapsed"] and r["peak_gb"] and r["mem_gb"]
            ]
        )
        memover = [
            r
            for r in measured
            if r["mem_gb"] >= T["mem_req_gb"]
            and r["peak_gb"] / r["mem_gb"] < T["mem_used_frac"]
        ]
        if len(memover) >= T["mem_min"]:
            flag(
                user,
                "mem_overrequest",
                f"{len(memover)} of {len(measured)} jobs used less than "
                f"{100 * T['mem_used_frac']:.0f}% of the memory they requested",
                memover,
                lambda r: f"used {r['peak_gb']:.0f}G of {r['mem_gb']:.0f}G",
            )

        nogpu = [r for r in rs if r["gpus"] == 0]
        if len(nogpu) >= T["nogpu_min"]:
            flag(
                user,
                "no_gpu",
                f"{count(len(nogpu), 'job')} ran on H200 nodes without a GPU",
                nogpu,
                lambda r: f"{r['cpus']} cpu, {r['mem_gb']:.0f}G",
            )

        idle_runs = [
            r
            for r in rs
            if session_name(r) and r["gpus"] and r["end"] and r["gpu_used"] is False
        ]
        idle_gpu_h = sum(r["elapsed"] * r["gpus"] for r in idle_runs) / 3600
        if idle_gpu_h >= T["idle_gpu_hours"]:
            idle = one_per_job(idle_runs)
            for r in idle:
                runs = [x for x in idle_runs if x["JobIDRaw"] == r["JobIDRaw"]]
                r["_idle_runs"] = len(runs)
                r["_idle_gpu_h"] = sum(x["elapsed"] * x["gpus"] for x in runs) / 3600
            flag(
                user,
                "idle_sessions",
                f"{count(len(idle), 'interactive session')} held {idle_gpu_h:.0f} GPU-hours "
                f"with no GPU utilization or GPU memory use recorded",
                idle,
                lambda r: f"{session_name(r)}, {r['gpus']} gpu"
                + (
                    f", {r['_idle_runs']} idle runs, {r['_idle_gpu_h']:.1f} GPU-hours"
                    if r["_idle_runs"] > 1
                    else ""
                ),
            )

    # Restarts of preemptible jobs: -D keeps one row per attempt of a requeued job.
    # Interactive sessions are left out, since the checkpoint advice doesn't fit them.
    attempts = collections.defaultdict(list)
    for r in jobs:
        if r["Partition"] == cfg["preemptible"] and not session_name(r):
            attempts[r["JobIDRaw"]].append(r)
    restart_hits = collections.defaultdict(list)
    for jid, rs in attempts.items():
        if len(rs) < T["restart_min"] or any(r["state"] == "COMPLETED" for r in rs):
            continue
        gpu_h = sum(r["elapsed"] * r["gpus"] for r in rs) / 3600
        if gpu_h < T["restart_gpu_hours"]:
            continue
        ran = [r for r in rs if r["elapsed"] > 0 and r["end"]] or rs
        last = max(ran, key=lambda r: r["end"] or now)
        last["_attempts"], last["_gpu_h"] = len(rs), gpu_h
        restart_hits[last["User"]].append(last)
    for user, hits in restart_hits.items():
        flag(
            user,
            "restarts",
            f"{count(len(hits), label + ' job')} restarted {T['restart_min']}+ times without "
            f"completing",
            hits,
            lambda r: f"{r['_attempts']} attempts, {r['_gpu_h']:.1f} GPU-hours",
        )

    # Attribute each preemption to the high-priority job that started on the
    # same node right after it. Count only preemptors that ran < 5 min.
    starts_by_host = collections.defaultdict(list)
    for r in started:
        if r["Partition"] in cfg["high_prio"]:
            for h in expand_hosts(r["NodeList"]):
                starts_by_host[h].append(r)
    preempt_hits = collections.defaultdict(dict)
    for v in jobs:
        if v["state"] != "PREEMPTED" or not v["end"]:
            continue
        best = None
        for h in expand_hosts(v["NodeList"]):
            for r in starts_by_host[h]:
                d = (r["start"] - v["end"]).total_seconds()
                if -30 <= d <= 60 and (best is None or abs(d) < best[0]):
                    best = (abs(d), r)
        if (
            best
            and best[1]["elapsed"] < T["short_secs"]
            and best[1]["User"] != v["User"]
        ):
            r = best[1]
            r.setdefault("_victims", 0)
            r["_victims"] += 1
            preempt_hits[r["User"]][r["JobIDRaw"]] = r
    for user, d in preempt_hits.items():
        n_victims = sum(r["_victims"] for r in d.values())
        if n_victims >= T["preempt_min"]:
            flag(
                user,
                "preempting_short",
                f"{count(len(d), 'high-priority job')} under 5 minutes preempted "
                f"{count(n_victims, label + ' job')}",
                list(d.values()),
                lambda r: f"requested {r['gpus']} gpu, preempted {r['_victims']}",
            )

    return flags


def render_user(user, pats, start, now, cfg):
    url = cfg["policy_url"]
    lines = [
        f"Dear {user},",
        "",
        "THIS IS AN AUTOMATED MESSAGE.",
        "",
        f"The {cfg['cluster']} H200 GPUs are a limited, shared resource, and we "
        "review H200 jobs daily to help users get the most out of them. Your jobs "
        f"between {start:%Y-%m-%d} and {now:%Y-%m-%d} show the patterns below, "
        "each with a suggested change:",
        "",
    ]
    for i, (pat, (summary, evidence, total)) in enumerate(pats.items(), 1):
        head, advice, anchor = cfg["advice"][pat]
        lines += [
            f"{i}. {head}",
            f"   {summary}.",
            "",
            f"   {advice}",
            f"   Details: {url}#{anchor}",
            "",
        ]
        more = f" (showing {len(evidence)} of {total})" if total > len(evidence) else ""
        header = EV_HEADER
        if any(len(e) > len(EV_HEADER) for e in evidence):
            header += "  Details"
        lines += [f"   Example jobs{more}:", f"     {header}"]
        lines += [f"     {e}" for e in evidence] + [""]
    lines += [
        "Apart from CPU-only jobs, we flag a pattern only when it repeats. The "
        f"criteria for each are listed at {url}#usage-monitoring",
        "",
        "Inspect a job from a login node with,",
        "    sacct -j <jobid> --duplicates",
        "    seff <jobid>",
        "",
        "If you are not sure why this is happening, or need help restructuring "
        f"your workflow, reply to this email or write to {cfg['help_email']} "
        "with the job IDs and your submission script.",
        "",
        "Thank you,",
        cfg["signature"],
    ]
    return "\n".join(lines)


def send(to, subject, body, cfg):
    msg = EmailMessage()
    msg["From"] = f"{cfg['from_name']} <{cfg['from_addr']}>"
    msg["To"] = to
    msg["Cc"] = ", ".join(cfg["cc"])
    msg["Subject"] = subject
    msg["Date"] = formatdate(localtime=True)
    msg["Message-ID"] = make_msgid(domain=socket.getfqdn())
    msg.set_content(body)
    rcpts = sorted({to, *cfg["cc"]})
    subprocess.run(
        [*cfg["mail_cmd"], "-oi", "-f", cfg["from_addr"], "--", *rcpts],
        input=msg.as_string(),
        text=True,
        check=True,
    )


def main(cfg):
    ap = argparse.ArgumentParser(description=cfg["description"])
    ap.add_argument("--days", type=int, default=7, help="lookback window (default 7)")
    ap.add_argument(
        "--cooldown",
        type=int,
        default=7,
        help="days before re-emailing a user about the same pattern (default 7)",
    )
    ap.add_argument(
        "--send", action="store_true", help="send emails and write report/state"
    )
    ap.add_argument("--user", help="only report this user")
    ap.add_argument("--out-dir", default=cfg["out_dir"])
    a = ap.parse_args()

    now = dt.datetime.now().replace(microsecond=0)
    start = now - dt.timedelta(days=a.days)
    flags = analyze(load_jobs(start, now, cfg["partitions"]), now, cfg)
    if a.user:
        flags = {u: p for u, p in flags.items() if u == a.user}

    state_file = os.path.join(a.out_dir, "state.json")
    state = {}
    if os.path.exists(state_file):
        with open(state_file) as f:
            state = json.load(f)

    # Drop patterns emailed within the cooldown.
    cut = (now - dt.timedelta(days=a.cooldown)).date().isoformat()
    to_send = {}
    for user, pats in sorted(flags.items()):
        fresh = {p: v for p, v in pats.items() if state.get(user, {}).get(p, "") < cut}
        if fresh:
            to_send[user] = fresh

    report = [
        f"H200 best-practice check {now:%Y-%m-%d %H:%M}, window {start:%Y-%m-%d} to "
        f"{now:%Y-%m-%d}, {len(flags)} users flagged, {len(to_send)} to email",
        "",
    ]
    for user, pats in sorted(flags.items()):
        tag = "" if user in to_send else "  (cooldown)"
        report.append(f"{user}{tag}")
        for p, (summary, _, _) in pats.items():
            report.append(f"  {p:<17} {summary}")
    report = "\n".join(report)
    print(report)

    emails = cfg["get_emails"](list(to_send)) if to_send else {}

    for user, pats in to_send.items():
        body = render_user(user, pats, start, now, cfg)
        subject = f"{cfg['cluster']} H200 usage: suggestions for your recent jobs"
        if not a.send:
            print(f"\n{'=' * 78}\nTo: {emails.get(user)}\nSubject: {subject}\n\n{body}")
            continue
        if not emails.get(user):
            print(f"no email address for {user}, skipped", file=sys.stderr)
            continue
        try:
            send(emails[user], subject, body, cfg)
        except Exception as e:  # keep going for other users
            print(f"send failed for {user}: {e}", file=sys.stderr)
            continue
        for p in pats:
            state.setdefault(user, {})[p] = now.date().isoformat()
        os.makedirs(os.path.join(a.out_dir, "emails"), exist_ok=True)
        with open(
            os.path.join(a.out_dir, "emails", f"{now:%Y-%m-%d}_{user}.txt"), "w"
        ) as f:
            f.write(body + "\n")

    if a.send:
        os.makedirs(a.out_dir, exist_ok=True)
        with open(os.path.join(a.out_dir, f"{now:%Y-%m-%d}.txt"), "w") as f:
            f.write(report + "\n")
        tmp = state_file + ".tmp"
        with open(tmp, "w") as f:
            json.dump(state, f, indent=1, sort_keys=True)
        os.replace(tmp, state_file)
