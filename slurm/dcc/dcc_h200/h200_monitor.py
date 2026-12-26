#!/usr/bin/python3
"""Daily check of DCC H200 jobs against the best practices at
https://dcc.duke.edu/dcc/h200/#best-practices.

Looks back over a rolling window (default 7 days) and flags users whose jobs
repeatedly show one of the disruptive patterns listed there. A user is only
flagged if they had a matching job end in the last 24 h, so someone who has
already fixed their workflow is not emailed again. After an email, the same
pattern for the same user is suppressed for --cooldown days.

Idle interactive sessions (Open OnDemand apps and srun --pty shells) are
checked from the GPU usage Slurm records for each step, so a session is only
seen after it ends. Low GPU utilization of batch jobs is not checked here.
send_gpu_eff_email.sh covers it.

Usage:
  h200_monitor.py              # dry run: print the report and the emails
  h200_monitor.py --send       # email flagged users (CC staff), write report and state

Stdlib only, so it runs under the system /usr/bin/python3 (3.9) from cron.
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

PARTITIONS = ["scavenger-h200", "h200-shared", "h200-hp"]
HIGH_PRIO = {"h200-shared", "h200-hp"}

# One H200 node is 192 CPUs, ~2 TB RAM and 8 GPUs, so a fair share per GPU
# is 24 CPUs and ~250 GB. Jobs well above that strand GPUs on the node.
CPU_PER_GPU_MAX = 36
MEM_PER_GPU_MAX_GB = 375

# Thresholds are per user over the lookback window. They are plain counts, not
# shares of a user's jobs, because each disruptive job costs the same however
# many other jobs the user ran. Calibrated on DCC data from Nov-Dec 2026 to
# flag about 1-4 users per pattern per week.
T = {
    "short_secs": 300,  # "runs under five minutes" from the policy
    "short_min": 200,  # short completed jobs. A count, not a share: the cost is per job start
    "preempt_min": 10,  # scavenger jobs preempted by the user's short high-prio jobs
    "fail_min": 50,  # FAILED/OUT_OF_MEMORY jobs
    "cancel_min": 20,  # jobs the user cancelled within short_secs of starting
    "restart_min": 5,  # attempts of one scavenger job without completing
    "restart_gpu_hours": 8,  # GPU-hours spent on those attempts
    "timeout_min": 10,  # TIMEOUT jobs
    "walltime_jobs": 50,  # completed jobs ...
    "walltime_ratio": 0.05,  # ... with median elapsed/timelimit below this
    "oversize_min": 3,  # jobs above CPU_PER_GPU_MAX or MEM_PER_GPU_MAX_GB
    "nogpu_min": 1,  # jobs on H200 partitions that requested no GPU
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

GET_EMAIL = os.path.expanduser("~/dotfiles/slurm/dcc/get_email_address.sh")
SENDMAIL = "/usr/sbin/sendmail"
FROM_NAME = "Duke Research Computing"
FROM_ADDR = "rescomputing@duke.edu"
CC = ["uthpala.herath@duke.edu", "rescomputing@duke.edu"]
OUT_DIR = "/admin/reports/h200-monitor"
POLICY_URL = "https://dcc.duke.edu/dcc/h200/"

# Text for each pattern: (heading, what to do, section of the H200 page). The
# section anchors follow the headings in h200_best_practices.md, so keep them
# in step if a heading there changes.
ADVICE = {
    "short_runs": (
        "Many jobs that finish in under 5 minutes",
        "Every job start costs scheduling and node setup time. Run many short "
        "tasks inside one job, e.g., a loop over inputs, and give each array "
        "task a batch of inputs, not one.",
        "combine-short-tasks-into-one-job",
    ),
    "preempting_short": (
        "Short h200-hp or h200-shared jobs that preempted scavenger jobs",
        "Each start on h200-hp or h200-shared can preempt a scavenger-h200 job, "
        "which loses its work since the last checkpoint. Combine short tasks "
        "into fewer, longer jobs, or run short interruptible work on "
        "scavenger-h200, where it can't preempt anyone.",
        "combine-short-tasks-into-one-job",
    ),
    "failures": (
        "Repeated job failures",
        "Find the error in the job's output file and fix it before "
        "resubmitting. Run one test job to completion after any change, and "
        "cap automatic retries at 2 or 3.",
        "fix-failures-before-resubmitting",
    ),
    "cancellations": (
        "Repeated cancellations within minutes of starting",
        "Each start can preempt a scavenger-h200 job, even if you cancel it "
        "right away. Run one test job to completion after any change, before "
        "submitting the rest.",
        "fix-failures-before-resubmitting",
    ),
    "restarts": (
        "Scavenger jobs requeued repeatedly without finishing",
        "A preempted scavenger-h200 job restarts its batch script from the "
        "beginning. Save checkpoints and load the latest one at startup, then "
        "test it with `scontrol requeue <jobid>`. If the job can't checkpoint, "
        "run it on h200-shared or h200-hp.",
        "checkpoint-scavenger-h200-jobs",
    ),
    "timeouts": (
        "Repeated timeouts",
        "A job that reaches its time limit is stopped, and results not yet "
        "written to disk are lost. Write results as they are produced, check "
        "that the job is still making progress, and set --time from a measured "
        "run.",
        "fix-failures-before-resubmitting",
    ),
    "walltime": (
        "Time limits far above run time",
        "The scheduler can only backfill other jobs around yours when time "
        "limits are realistic. Set --time to the measured run time plus 25 to "
        "50%.",
        "request-what-your-job-uses",
    ),
    "oversized": (
        "CPU or memory requests above the per-GPU share",
        f"An H200 node has 24 CPUs and about 250 GB of memory per GPU. These "
        f"jobs requested more than {CPU_PER_GPU_MAX} CPUs or {MEM_PER_GPU_MAX_GB} GB "
        f"per GPU, which can leave the node's other GPUs without enough CPUs or "
        f"memory to run. If your jobs need this much, no change is needed. "
        f"Otherwise, check their use with `seff <jobid>` and request that plus "
        f"some headroom. The peak memory each job used is shown below where "
        f"Slurm recorded it.",
        "request-what-your-job-uses",
    ),
    "no_gpu": (
        "Jobs on H200 partitions that requested no GPU",
        "Run CPU-only work on the common or scavenger partitions.",
        "choose-the-right-resource",
    ),
    "mem_overrequest": (
        "Memory requests far above what jobs used",
        "Requested memory that a job doesn't use is unavailable to other jobs "
        "on the node. Set --mem to the peak reported by `seff <jobid>` (Memory "
        "Utilized) plus 20 to 30%.",
        "request-what-your-job-uses",
    ),
    "idle_sessions": (
        "Interactive sessions with no GPU activity",
        "Open OnDemand sessions and srun shells hold their GPUs until they end "
        "or reach their time limit, even after the browser tab is closed. "
        "Delete OnDemand sessions under My Interactive Sessions when you're "
        "done, set the time limit to how long you'll work, and use a CPU "
        "partition for sessions that don't need a GPU.",
        "end-idle-interactive-sessions",
    ),
}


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


def load_jobs(start, end):
    """Allocation rows, one per attempt (-D). Steps are read for two things.

    Peak memory: the largest per-step total over the job's steps. With
    jobacct_gather/cgroup this can include page cache, so it errs high and the
    memory check errs toward not flagging.

    GPU use: whether any step recorded nonzero gres/gpuutil or gres/gpumem.
    Slurm records one value per task, so this can't tell a session that never
    used its GPU from one that stopped using it before the end. Steps without
    these fields leave the job's GPU use unknown (None), never idle.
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
            ",".join(PARTITIONS),
            "--format=" + ",".join(FIELDS),
        ]
    )
    jobs, peak, gpu_used = [], {}, {}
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
                # Any busy step makes the job busy; otherwise one step
                # without data leaves it unknown.
                prev = gpu_used.get(jid, False)
                if prev is True or busy is True:
                    gpu_used[jid] = True
                elif prev is None or busy is None:
                    gpu_used[jid] = None
                else:
                    gpu_used[jid] = False
            continue
        r["state"] = r["State"].split()[0]
        r["elapsed"] = int(r["ElapsedRaw"] or 0)
        r["limit_min"] = int(r["TimelimitRaw"]) if r["TimelimitRaw"].isdigit() else None
        r["start"] = parse_time(r["Start"])
        r["end"] = parse_time(r["End"])
        r["cpus"], r["mem_gb"], r["gpus"] = tres(r["AllocTRES"])
        jobs.append(r)
    for r in jobs:
        # Missing metrics stay None, never 0, as the policy requires.
        r["peak_gb"] = peak.get(r["JobIDRaw"])
        r["gpu_used"] = gpu_used.get(r["JobIDRaw"])
    return jobs


def uid_of(user, cache={}):
    if user not in cache:
        try:
            cache[user] = str(pwd.getpwnam(user).pw_uid)
        except KeyError:
            cache[user] = None
    return cache[user]


def ev(r, extra=""):
    """One evidence line for a job."""
    mins = r["elapsed"] / 60
    lim = f"{r['limit_min']}m" if r["limit_min"] is not None else "?"
    return (
        f"{r['JobID']:<16} {r['Partition']:<15} {r['state']:<13} "
        f"ran {mins:7.1f}m / limit {lim:>6}  {extra}"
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


def analyze(jobs, now):
    """Return {user: {pattern: (summary, [evidence lines], recent_flag)}}."""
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
            and (
                r["cpus"] / r["gpus"] > CPU_PER_GPU_MAX
                or r["mem_gb"] / r["gpus"] > MEM_PER_GPU_MAX_GB
            )
        ]
        if len(big) >= T["oversize_min"]:
            flag(
                user,
                "oversized",
                f"{len(big)} jobs requested more than {CPU_PER_GPU_MAX} CPUs or "
                f"{MEM_PER_GPU_MAX_GB} GB per GPU",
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
                f"{len(nogpu)} jobs ran on H200 nodes without a GPU",
                nogpu,
                lambda r: f"{r['cpus']} cpu, {r['mem_gb']:.0f}G",
            )

        idle = [
            r
            for r in rs
            if session_name(r)
            and r["gpus"]
            and r["gpu_used"] is False
        ]
        idle_gpu_h = sum(r["elapsed"] * r["gpus"] for r in idle) / 3600
        if idle_gpu_h >= T["idle_gpu_hours"]:
            flag(
                user,
                "idle_sessions",
                f"{len(idle)} interactive sessions held {idle_gpu_h:.0f} GPU-hours "
                f"with no GPU utilization or GPU memory use recorded",
                idle,
                lambda r: f"{session_name(r)}, {r['gpus']} gpu",
            )

    # Scavenger restarts: -D keeps one row per attempt of a requeued job.
    attempts = collections.defaultdict(list)
    for r in jobs:
        if r["Partition"] == "scavenger-h200":
            attempts[r["JobIDRaw"]].append(r)
    restart_hits = collections.defaultdict(list)
    for jid, rs in attempts.items():
        if len(rs) < T["restart_min"] or any(r["state"] == "COMPLETED" for r in rs):
            continue
        gpu_h = sum(r["elapsed"] * r["gpus"] for r in rs) / 3600
        if gpu_h < T["restart_gpu_hours"]:
            continue
        ran = [r for r in rs if r["elapsed"] > 0] or rs
        last = max(ran, key=lambda r: r["end"] or now)
        last["_attempts"], last["_gpu_h"] = len(rs), gpu_h
        restart_hits[last["User"]].append(last)
    for user, hits in restart_hits.items():
        flag(
            user,
            "restarts",
            f"{len(hits)} scavenger job(s) restarted {T['restart_min']}+ times without "
            f"completing",
            hits,
            lambda r: f"{r['_attempts']} attempts, {r['_gpu_h']:.1f} GPU-h",
        )

    # Attribute each preemption to the high-priority job that started on the
    # same node right after it. Count only preemptors that ran < 5 min.
    starts_by_host = collections.defaultdict(list)
    for r in started:
        if r["Partition"] in HIGH_PRIO:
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
                f"{len(d)} high-priority jobs under 5 minutes preempted {n_victims} "
                f"scavenger jobs",
                list(d.values()),
                lambda r: f"preempted {r['_victims']}",
            )

    return flags


def render_user(user, pats, start, now):
    lines = [
        f"Dear {user},",
        "",
        "THIS IS AN AUTOMATED MESSAGE.",
        "",
        "The DCC H200 GPUs are a limited, shared resource, and we review H200 "
        "jobs daily to help users get the most out of them. Your jobs between "
        f"{start:%Y-%m-%d} and {now:%Y-%m-%d} show the patterns below, each with "
        "a suggested change:",
        "",
    ]
    for i, (pat, (summary, evidence, total)) in enumerate(pats.items(), 1):
        head, advice, anchor = ADVICE[pat]
        lines += [
            f"{i}. {head}",
            f"   {summary}.",
            "",
            f"   {advice}",
            f"   Details: {POLICY_URL}#{anchor}",
            "",
        ]
        more = f" (showing {len(evidence)} of {total})" if total > len(evidence) else ""
        lines += [f"   Example jobs{more}:"] + [f"     {e}" for e in evidence] + [""]
    lines += [
        "Apart from CPU-only jobs, we flag a pattern only when it repeats. The "
        f"criteria for each are listed at {POLICY_URL}#usage-monitoring",
        "",
        "Inspect a job from a login node with,",
        "    sacct -j <jobid> --duplicates",
        "    seff <jobid>",
        "",
        "If you are not sure why this is happening, or need help restructuring "
        "your workflow, reply to this email or write to rescomputing@duke.edu "
        "with the job IDs and your submission script.",
        "",
        "Thank you,",
        "Duke Research Computing",
    ]
    return "\n".join(lines)


def send(to, subject, body):
    msg = EmailMessage()
    msg["From"] = f"{FROM_NAME} <{FROM_ADDR}>"
    msg["To"] = to
    msg["Cc"] = ", ".join(CC)
    msg["Subject"] = subject
    msg["Date"] = formatdate(localtime=True)
    msg["Message-ID"] = make_msgid(domain=socket.getfqdn())
    msg.set_content(body)
    rcpts = sorted({to, *CC})
    subprocess.run(
        [SENDMAIL, "-oi", "-f", FROM_ADDR, "--", *rcpts],
        input=msg.as_string(),
        text=True,
        check=True,
    )


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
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
    ap.add_argument("--out-dir", default=OUT_DIR)
    a = ap.parse_args()

    now = dt.datetime.now().replace(microsecond=0)
    start = now - dt.timedelta(days=a.days)
    flags = analyze(load_jobs(start, now), now)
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

    emails = {}
    if to_send:
        out = run([GET_EMAIL, *to_send]).splitlines()
        emails = dict(zip(to_send, out))

    for user, pats in to_send.items():
        body = render_user(user, pats, start, now)
        subject = "DCC H200 usage: suggestions for your recent jobs"
        if not a.send:
            print(f"\n{'=' * 78}\nTo: {emails.get(user)}\nSubject: {subject}\n\n{body}")
            continue
        try:
            send(emails[user], subject, body)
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


if __name__ == "__main__":
    main()
