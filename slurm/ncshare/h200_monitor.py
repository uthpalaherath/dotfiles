#!/usr/bin/python3
"""Daily check of NCShare H200 jobs against the best practices at
https://userguide.ncshare.org/guides/gpu/#best-practices.

The checks live in slurm/utilities/gpu_monitor.py, shared with DCC. This file
holds the NCShare settings and the email advice text.

Usage:
  h200_monitor.py              # dry run: print the report and the emails
  h200_monitor.py --send       # email flagged users (CC staff), write report and state
"""

import os
import sys

sys.path.append(os.path.expanduser("~/dotfiles/slurm/utilities"))
import gpu_monitor  # noqa: E402

GET_EMAIL = os.path.expanduser("~/dotfiles/slurm/ncshare/get_email_address.sh")

# One GPU node has 192 CPUs, 1,920 GB of usable memory and 8 H200s, so a fair
# share per GPU is 24 CPUs and 240 GB. The GPU partitions cap memory at 10 GB
# per CPU, so a large --mem also raises the CPU count. Flag at 1.5x the share.
CPU_PER_GPU_MAX = 36
MEM_PER_GPU_MAX_GB = 360


def get_emails(users):
    """One lookup per user, since get_email_address.sh also expands groups."""
    emails = {}
    for u in users:
        try:
            out = gpu_monitor.run([GET_EMAIL, "-e", u]).split()
        except Exception:
            out = []
        if out:
            emails[u] = out[0]
    return emails


# Text for each pattern: (heading, what to do, section of the GPU guide). The
# anchors follow the headings of the Best Practices section of the GPU guide,
# so keep them in step if a heading there changes.
ADVICE = {
    "short_runs": (
        "Many jobs that finish in under 5 minutes",
        "Every job start costs scheduling and node setup time. Run many short "
        "tasks inside one job, e.g., a loop over inputs, and give each array "
        "task a batch of inputs, not one.",
        "combine-short-tasks-into-one-job",
    ),
    "preempting_short": (
        "Short gpu-hp or interactive-gpu jobs that preempted gpu jobs",
        "Each start on gpu-hp or interactive-gpu can preempt a job on the gpu "
        "partition, which loses its work since the last checkpoint. Combine "
        "short tasks into fewer, longer jobs, or run short interruptible work "
        "on gpu, where it can't preempt other H200 jobs.",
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
        "Each start on gpu-hp or interactive-gpu can preempt a job on the gpu "
        "partition, even if you cancel it right away. Run one test job to "
        "completion after any change, before submitting the rest.",
        "fix-failures-before-resubmitting",
    ),
    "restarts": (
        "gpu jobs requeued repeatedly without finishing",
        "A preempted job on the gpu partition restarts its batch script from "
        "the beginning. Save checkpoints and load the latest one at startup, "
        "then test it with `scontrol requeue <jobid>`. If the job can't "
        "checkpoint and your institution has gpu-hp access, run it on gpu-hp.",
        "checkpoint-gpu-jobs",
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
        f"A GPU node has 24 CPUs and about 240 GB of memory per GPU. These jobs "
        f"requested more than {CPU_PER_GPU_MAX} CPUs or {MEM_PER_GPU_MAX_GB} GB "
        f"per GPU, which can leave the node's other GPUs without enough CPUs or "
        f"memory to run. The GPU partitions allow 10 GB per CPU, so a large "
        f"--mem also raises the CPU count. If your jobs need this much, no "
        f"change is needed. Otherwise, check their use with `seff <jobid>` and "
        f"request that plus some headroom. The peak memory each job used is "
        f"shown below where Slurm recorded it.",
        "request-what-your-job-uses",
    ),
    "no_gpu": (
        "Jobs on GPU partitions that requested no GPU",
        "Run CPU-only work on the common partition, or on common-lm for "
        "large-memory jobs.",
        "choose-the-right-resource",
    ),
    "mem_overrequest": (
        "Memory requests far above what jobs used",
        "Requested memory that a job doesn't use is unavailable to other jobs "
        "on the node, and on the GPU partitions every 10 GB also takes a CPU. "
        "Set --mem to the peak reported by `seff <jobid>` (Memory Utilized) "
        "plus 20 to 30%.",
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

CFG = {
    "cluster": "NCShare",
    "description": "Daily check of NCShare H200 jobs against the GPU best practices.",
    "partitions": ["gpu", "interactive-gpu", "gpu-hp"],
    "high_prio": {"interactive-gpu", "gpu-hp"},
    "preemptible": "gpu",
    "preemptible_label": "gpu-partition",
    "cpu_per_gpu_max": CPU_PER_GPU_MAX,
    "mem_per_gpu_max_gb": MEM_PER_GPU_MAX_GB,
    # Calibrated on NCShare data from Dec 2026 to flag about 1-4 users per
    # pattern per week. Keep in step with the Usage monitoring table in the
    # GPU guide.
    "thresholds": {
        "short_min": 40,
        "fail_min": 20,
        "cancel_min": 10,
        "timeout_min": 12,
        "restart_min": 15,
        "restart_gpu_hours": 20,
        "walltime_jobs": 10,
        "mem_min": 10,
    },
    "advice": ADVICE,
    "policy_url": "https://userguide.ncshare.org/guides/gpu/",
    "get_emails": get_emails,
    "mail_cmd": ["msmtp", "--host=ncshare-com-01.ncshare.org", "--port=25"],
    "from_name": "NCShare",
    "from_addr": "info@ncshare.org",
    "cc": ["uthpala.herath@duke.edu", "info@ncshare.org"],
    "help_email": "info@ncshare.org",
    "signature": "NCShare",
    "out_dir": "/data/admin/reports/h200-monitor",
}

if __name__ == "__main__":
    gpu_monitor.main(CFG)
