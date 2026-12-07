#!/bin/bash
# Monthly per-account GPU-hours + efficiency for every DCC H200 partition,
# one CSV per partition in /admin/reports/monthly.
#
#   ./monthly_account_gpu_hours_all.sh            # last complete month
#   ./monthly_account_gpu_hours_all.sh 2026-11    # a given month
#   FORCE=1 ./monthly_account_gpu_hours_all.sh    # overwrite existing CSVs
#
# Run on a LOGIN node: the efficiency pass needs slurm-gpu, which is not
# installed on compute nodes.
#
# Run it early each month for the month just ended, and only then. DCC's
# slurmdbd has PurgeJobAfter=2 months and PurgeStepAfter=1 month, so a month
# re-pulled later comes back short on hours (sreport job reads the purged job
# records) and with zero efficiency (slurm-gpu reads step data). Re-pulling
# also overwrites the good file, which is how Sep and Oct 2026 were lost.
# monthly_account_gpu_hours.sh refuses to overwrite without --force. This
# wrapper skips existing CSVs so one partition already done doesn't stop the
# others, and passes --force through when FORCE=1.
set -euo pipefail

HERE="$HOME/dotfiles/slurm/utilities"
OUTDIR="/admin/reports/monthly"
PARTITIONS=(h200-hp scavenger-h200 h200-shared)
MONTH="${1:-$(date -d "$(date +%Y-%m-01) -1 month" +%Y-%m)}"

for part in "${PARTITIONS[@]}"; do
  out="$OUTDIR/${part}-by-account-${MONTH}.csv"
  if [[ -e "$out" && "${FORCE:-0}" != 1 ]]; then
    echo "skip $part: $out exists (FORCE=1 to overwrite)" >&2
    continue
  fi
  force=()
  [[ "${FORCE:-0}" == 1 ]] && force=(--force)
  "$HERE/monthly_account_gpu_hours.sh" -r "$part" -S "$MONTH" -E "$MONTH" --with-efficiency "${force[@]}"
done
