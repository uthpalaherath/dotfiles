#!/usr/bin/python3
"""Daily check of DCC H200 jobs against the best practices at
https://dcc.duke.edu/dcc/h200/#best-practices.

The checks live in slurm/utilities/gpu_monitor.py, shared with NCShare. This
file holds the DCC settings and the email advice text.

Usage:
  h200_monitor.py              # dry run: print the report and the emails
  h200_monitor.py --send       # email flagged users (CC staff), write report and state
"""

import os
import sys

sys.path.append(os.path.expanduser("~/dotfiles/slurm/utilities"))
import gpu_monitor  # noqa: E402

GET_EMAIL = os.path.expanduser("~/dotfiles/slurm/dcc/get_email_address.sh")

# One H200 node has 192 CPUs, 1,920 GB of usable memory and 8 GPUs, so a fair
# share per GPU is 24 CPUs and 240 GB. The H200 partitions cap memory at 10 GB
# per CPU, so a large --mem also raises the CPU count. Flag at 1.5x the share.
CPU_PER_GPU_MAX = 36
MEM_PER_GPU_MAX_GB = 360


def get_emails(users):
    """get_email_address.sh prints one address per NetID, in argument order."""
    out = gpu_monitor.run([GET_EMAIL, *users]).splitlines()
    return dict(zip(users, out))


# Text for each pattern: (heading, what to do, section of the H200 page). The
# anchors follow the headings of the Best Practices section on the H200 page,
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
        "Short h200-hp or h200-shared jobs that preempted scavenger-h200 jobs",
        "Each start on h200-hp or h200-shared can preempt a scavenger-h200 job, "
        "which loses its work since the last checkpoint. Combine short tasks "
        "into fewer, longer jobs, or run short interruptible work on "
        "scavenger-h200, where it can't preempt other H200 jobs.",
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
        "scavenger-h200 jobs requeued repeatedly without finishing",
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
        f"An H200 node has 24 CPUs and about 240 GB of memory per GPU. These "
        f"jobs requested more than {CPU_PER_GPU_MAX} CPUs or {MEM_PER_GPU_MAX_GB} GB "
        f"per GPU, which can leave the node's other GPUs without enough CPUs or "
        f"memory to run. The H200 partitions allow 10 GB per CPU, so a large "
        f"--mem also raises the CPU count. If your jobs need this much, no "
        f"change is needed. Otherwise, check their use with `seff <jobid>` and "
        f"request that plus some headroom. The peak memory each job used is "
        f"shown below where Slurm recorded it.",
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

CFG = {
    "cluster": "DCC",
    "description": "Daily check of DCC H200 jobs against the H200 best practices.",
    "partitions": ["scavenger-h200", "h200-shared", "h200-hp"],
    "high_prio": {"h200-shared", "h200-hp"},
    "preemptible": "scavenger-h200",
    "preemptible_label": "scavenger-h200",
    "cpu_per_gpu_max": CPU_PER_GPU_MAX,
    "mem_per_gpu_max_gb": MEM_PER_GPU_MAX_GB,
    "thresholds": {},
    "advice": ADVICE,
    "policy_url": "https://dcc.duke.edu/dcc/h200/",
    "get_emails": get_emails,
    "mail_cmd": ["/usr/sbin/sendmail"],
    "from_name": "Duke Research Computing",
    "from_addr": "rescomputing@duke.edu",
    "cc": ["uthpala.herath@duke.edu", "rescomputing@duke.edu"],
    "help_email": "rescomputing@duke.edu",
    "signature": "Duke Research Computing",
    "out_dir": "/admin/reports/h200-monitor",
}

if __name__ == "__main__":
    gpu_monitor.main(CFG)
