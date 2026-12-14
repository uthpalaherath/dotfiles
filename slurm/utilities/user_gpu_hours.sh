#!/usr/bin/env bash
# user_gpu_hours.sh
#
# GPU-hours a user consumed on a partition within a time window. Jobs that
# overlap the window are truncated to it, and running jobs count up to END.
# Earlier runs of requeued jobs (-D) are included.
#
# Usage:
#   user_gpu_hours.sh -u USER -r PARTITION [-S STARTDATE] [-E ENDDATE] [-A ACCOUNT[,ACCOUNT...]]
#
#   -S defaults to today, -E to now. Without -A, all of the user's accounts count.
#
# Example:
#   user_gpu_hours.sh -u ukh -r h200-hp -S 2026-11-01 -E 2026-12-01 -A rescomp

set -euo pipefail

USER_NAME=""
PART=""
START="$(date -d 'today' +%Y-%m-%d)"
END="now"
ACCOUNT=""

usage() {
  echo "Usage: $0 -u USER -r PARTITION [-S STARTDATE] [-E ENDDATE] [-A ACCOUNT[,ACCOUNT...]]"
  echo "Example: $0 -u ukh -r h200-hp -S 2026-11-01 -E 2026-12-01 -A rescomp"
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -u|--user)      USER_NAME="$2"; shift 2;;
    -r|--partition) PART="$2"; shift 2;;
    -S|--start)     START="$2"; shift 2;;
    -E|--end)       END="$2"; shift 2;;
    -A|--account)   ACCOUNT="$2"; shift 2;;
    -h|--help)      usage; exit 0;;
    *) echo "Unknown arg: $1" >&2; usage >&2; exit 2;;
  esac
done

if [[ -z "$USER_NAME" || -z "$PART" ]]; then
  echo "-u and -r are required." >&2
  usage >&2
  exit 2
fi

SACCT_CMD=(sacct -X -D -T -n -P -a -u "$USER_NAME" -r "$PART" -S "$START" -E "$END"
           -o JobID,ElapsedRaw,AllocTRES)
if [[ -n "$ACCOUNT" ]]; then
  SACCT_CMD+=(-A "$ACCOUNT")
fi

"${SACCT_CMD[@]}" |
awk -F'|' '
    {
        n = 0
        if (match($3, /gres\/gpu(:[^=,]+)?=[0-9]+/)) {
            s = substr($3, RSTART, RLENGTH); sub(/.*=/, "", s); n = s
        }
        gs += n * $2
    }
    END { printf "%.2f GPU-hours\n", gs / 3600 }'
