#!/usr/bin/env bash
# Print comma-separated lists of the DCC H200 accounts found in Slurm:
# <lab>_h200_hp (h200-hp partition) and <lab>_h200_s (h200-shared partition).
#
# Usage:
#   get_accounts_h200.sh [-1]
#
#   -1  One account per line instead of comma-separated.

set -euo pipefail

SEP=,
case "${1:-}" in
    "") ;;
    -1) SEP=$'\n' ;;
    -h|--help) sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "Usage: $0 [-1]" >&2; exit 1 ;;
esac

# Account-level associations have an empty user field.
mapfile -t accounts < <(sacctmgr -nP show assoc format=account,user \
    | awk -F'|' '$2 == "" && $1 ~ /_h200_(s|hp)$/ { print $1 }' | sort -u)

join() {
    local IFS=$'\n'
    grep -E "$1" <<< "${accounts[*]}" | paste -sd "$SEP" || true
}

printf 'h200-hp Accounts:\n%s\n\n' "$(join '_h200_hp$')"
printf 'h200-shared Accounts:\n%s\n' "$(join '_h200_s$')"
