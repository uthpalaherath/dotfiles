# Hand-off: deploying the H200 monitor on NCShare

For Claude on the owner's Mac. The monitor was built and tested on DCC, where it has run daily in dry-run mode since 2026-12-09. The NCShare version has never run on NCShare. You'll test it there, calibrate it, and add a Best Practices section to the NCShare GPU guide. Delete this file once that's done.

## Ground rules

- Dry runs only. Never pass `--send`. That emails real users.
- Don't edit any crontab, and don't stage, commit or push in either repository. The owner does that.
- Run cluster commands only through `ssh ncshare-agent '<command>'` and `ssh dcc-agent '<command>'`, never on a login node. NCShare agent jobs end after 1 hour, so a long session may need to reconnect.
- Don't change thresholds or email text without the owner's approval. Propose changes, with the data behind them.
- `slurm/utilities/gpu_monitor.py` is shared with DCC, where it runs from cron. If you change it, check that DCC output doesn't change (see task 5) and say exactly what you changed.

## Where things are

| What | Where |
| --- | --- |
| Shared engine: sacct parsing, all checks, email rendering, cooldown state | `slurm/utilities/gpu_monitor.py` |
| NCShare settings: partitions, per-GPU limits, email text and anchors, mail command, output directory | `slurm/ncshare/h200_monitor.py` |
| DCC settings, for comparison | `slurm/dcc/dcc_h200/h200_monitor.py` |
| dotfiles on NCShare | `/hpc/home/uherathmudiyanselage1/dotfiles` (`~/dotfiles` there) |
| dotfiles on DCC | `/hpc/home/ukh/dotfiles` |
| Draft Best Practices section for the NCShare GPU guide | `/hpc/home/ukh/ncshare_gpu_best_practices.md` on DCC. Read it with `ssh dcc-agent 'cat ~/ncshare_gpu_best_practices.md'` |
| NCShare user guide source | `/Users/ukh/dev/userguide` on the Mac. The page is https://userguide.ncshare.org/guides/gpu/ |

Before task 1, check that the NCShare clone has these files with `ssh ncshare-agent 'ls ~/dotfiles/slurm/ncshare/h200_monitor.py ~/dotfiles/slurm/utilities/gpu_monitor.py'`. If they're missing, ask the owner to commit, push and pull there.

Usage on NCShare,

```bash
ssh ncshare-agent '/usr/bin/python3 ~/dotfiles/slurm/ncshare/h200_monitor.py'              # dry run, 7 days
ssh ncshare-agent '/usr/bin/python3 ~/dotfiles/slurm/ncshare/h200_monitor.py --days 30'
ssh ncshare-agent '/usr/bin/python3 ~/dotfiles/slurm/ncshare/h200_monitor.py --user <name>'
```

A dry run prints a summary of flagged users and then every email it would send. It writes nothing.

## How the checks work

All checks use one `sacct -a -D -P` call over the window, covering the partitions in `CFG["partitions"]`. `-D` keeps one row per run of a requeued job. Step rows supply peak memory and GPU use.

- Thresholds are plain counts over the window, not shares of a user's jobs. On DCC, share-based rules mostly let heavy users off.
- A pattern is only flagged if at least one matching job ended in the last 24 h.
- After an email, the same pattern for the same user is suppressed for 7 days. The cooldown is kept in `state.json`, which is only written with `--send`.
- Checks based on what a job requested (CPU or memory per GPU, unused memory) count each job once. Event-based checks (failures, timeouts, quick cancellations) count each run.
- Quick cancellations only count jobs that the owner cancelled within 5 minutes of the start.
- Preemption attribution is inferred. Slurm doesn't record who caused a preemption. Each PREEMPTED `gpu` job is matched to the closest `gpu-hp` or `interactive-gpu` job that started on the same node between 30 s before and 60 s after it ended. On DCC, about 89% of preemptions matched, almost all within 10 s.
- Idle sessions are jobs named `sys/dashboard/...` (Open OnDemand) or `bash`, `sh`, `zsh`, `tcsh`, `interactive` (`srun --pty`). A session counts as idle if every non-extern step recorded `gres/gpuutil=0` and `gres/gpumem=0`. A step without those fields makes the job unknown, never idle. Slurm stores one value per task, so we can't tell "never used the GPU" from "not using it at the end".
- Low GPU utilization is not checked here. `send_gpu_eff_email_ncshare.sh` covers it.

## Tasks

### 1. Check the NCShare environment

Report what you find for each.

- `/usr/bin/python3 --version`. It needs 3.7 or newer.
- Node shape, from `scontrol show node <gpu node>`: `CPUTot`, `RealMemory`, `MemSpecLimit`, `Gres`. The config assumes 192 CPUs, 1,920 GB usable and 8 H200s, so 24 CPUs and 240 GB per GPU, with flags at 36 CPUs or 360 GB per GPU. Also confirm `MaxMemPerCPU` is 10 GB on the GPU partitions.
- Partition config for `gpu`, `interactive-gpu` and `gpu-hp`: `PriorityTier`, `PreemptMode`, `DefaultTime`, `MaxTime`. Confirm that `gpu` jobs are preempted by the other two and by nothing else.
- GPU accounting: confirm `AccountingStorageTRES` includes `gres/gpuutil` and `gres/gpumem`, and that recent `gpu` job steps show them in `TRESUsageInTot`.
- OnDemand job names: list the distinct `JobName` values of the last 30 days on the GPU partitions. Confirm that Jupyter Lab and RStudio sessions start with `sys/dashboard/`. If they don't, the idle-session check misses them, and `OOD_PREFIX` in the engine needs a per-cluster setting.
- Email lookup: `~/dotfiles/slurm/ncshare/get_email_address.sh -e <a user>` should print one address.

`JobFileAppend = 0` on both clusters is already confirmed.

### 2. Run it

Run a 7-day and a 30-day dry run. Report any errors. Check that every email's `To:` line shows an address, not `None`.

### 3. Check results independently

Pick at least four flagged items of different patterns and recount them with your own `sacct` queries, not the engine's code. Include one preemption: take a short `gpu-hp` or `interactive-gpu` job and find the preempted `gpu` jobs on the same node at its start time.

### 4. Calibrate the thresholds

The thresholds are the DCC values (`DEFAULT_T` in the engine). NCShare has 32 GPUs, where DCC has 72, so some will be too high. For each pattern, compute per-user counts in four consecutive 7-day windows, ending today, 7, 14 and 21 days ago. Propose thresholds that flag about 1 to 4 users per pattern per week, and show the counts behind each one. If the owner approves, set the overrides in `CFG["thresholds"]` in `slurm/ncshare/h200_monitor.py`. Don't change `DEFAULT_T`, because DCC uses it.

The DCC values,

| Key | Value | Meaning |
| --- | --- | --- |
| `short_min` | 200 | Completed jobs under 5 min |
| `preempt_min` | 10 | Preemptions caused by the user's short high-priority jobs |
| `fail_min` | 50 | FAILED or OUT_OF_MEMORY jobs |
| `cancel_min` | 20 | Own cancellations within 5 min of start |
| `timeout_min` | 10 | TIMEOUT jobs |
| `restart_min`, `restart_gpu_hours` | 5, 8 | Runs of one `gpu` job without completing, and the GPU-hours they used |
| `walltime_jobs`, `walltime_ratio` | 50, 0.05 | Completed jobs, and the median share of the time limit used |
| `oversize_min` | 3 | Jobs above the per-GPU CPU or memory limit |
| `mem_min` | 20 | Jobs of 30 min or longer that requested 128 GB or more and used under 20% |
| `nogpu_min` | 1 | CPU-only jobs on a GPU partition |
| `idle_gpu_hours` | 8 | GPU-hours held by idle interactive sessions |

### 5. If you changed the shared engine

Run a DCC dry run before and after your change on the same data and compare the output, e.g., with `ssh dcc-agent '/usr/bin/python3 ~/dotfiles/slurm/dcc/dcc_h200/h200_monitor.py'`. The flags and emails should be identical. Keep in mind that the DCC clone only sees your change once it's on disk there.

### 6. Add the Best Practices section to the NCShare GPU guide

1. Find the GPU guide source in `/Users/ukh/dev/userguide` (the page at `/guides/gpu/`). Read that repository's own agent instructions first, if it has any.
2. Add the draft section from `/hpc/home/ukh/ncshare_gpu_best_practices.md` at the end of the page, after "Measuring efficiency".
3. Match the page's existing syntax for admonitions, code-block titles and links. The draft uses `> [!example]`-style callouts, `title="..."` on code blocks, and relative links such as `efficiency.md` and `../ondemand/index.md`. Fix any link that doesn't resolve from the page's location.
4. Check that the section headings produce these anchors, because the emails link to them: `choose-the-right-resource`, `request-what-your-job-uses`, `combine-short-tasks-into-one-job`, `checkpoint-gpu-jobs`, `fix-failures-before-resubmitting`, `end-idle-interactive-sessions`, `usage-monitoring`. If the repository can build the site locally, build it and confirm.
5. Update the Usage monitoring table so every threshold matches `slurm/ncshare/h200_monitor.py`, including any changes from task 4.
6. Check the draft's NCShare claims against what you found in task 1, e.g., 24 CPUs and ~240 GB per GPU, 10 GB per CPU, and `gpu` preempted by `gpu-hp` and `interactive-gpu`.
7. The draft says a repeated pattern "will be reviewed with your institutional representative, and your GPU access may be paused". Ask the owner to confirm that policy before finishing.

The owner's writing rules apply to anything you write in the docs: no em or en dashes in prose, at most one or two bold phrases, a comma (not a colon) at the end of a sentence that introduces a code block, no semicolons joining clauses, "e.g.," with a comma, and "i.e." without one.

## Report back

- The environment findings from task 1, with anything that doesn't match the config.
- Dry-run results: errors, users flagged, and patterns that never fire.
- The independent checks and whether each one matched.
- Proposed thresholds with their supporting counts.
- The docs change: which file you edited, link or anchor fixes, and whether the site built.
- Anything in the email text that's wrong for NCShare.
