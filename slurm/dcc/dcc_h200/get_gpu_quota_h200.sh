#!/usr/bin/env bash
# Show the billing GrpTRESMins quota, usage and remaining balance of each lab's
# shared H200 QoS. The QoS is taken from the QoS list of the lab's
# <lab>_h200_hp / <lab>_h200_s accounts (normally <lab>_h200).
#
# Usage:
#   get_gpu_quota_h200.sh [-H]
#
#   -H  Show GPU-hours instead of GPU-minutes.

set -euo pipefail

show_hours=false
case "${1:-}" in
    "") ;;
    -H) show_hours=true ;;
    -h|--help) sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "Usage: $0 [-H]" >&2; exit 1 ;;
esac

# qos|accounts for every *_h200 QoS attached to an H200 account.
QOS_ACCTS=$(sacctmgr -nP show assoc format=account,user,qos | awk -F'|' '
    $2 == "" && $1 ~ /_h200_(s|hp)$/ {
        n = split($3, q, ",")
        for (i = 1; i <= n; i++)
            if (q[i] ~ /_h200$/)
                acc[q[i]] = (q[i] in acc) ? acc[q[i]] "," $1 : $1
    }
    END { for (k in acc) print k "|" acc[k] }' | sort)

if [[ -z "$QOS_ACCTS" ]]; then
    echo "No <lab>_h200_hp or <lab>_h200_s accounts with a *_h200 QoS found." >&2
    exit 1
fi

# qos|limit|used for all QoS, from one assoc_mgr dump. Limit is N when unset.
USAGE=$(scontrol show assoc_mgr flags=qos | awk '
    /^QOS=/ { sub(/^QOS=/, ""); sub(/\(.*/, ""); qos = $0 }
    /^ *GrpTRESMins=/ && qos != "" {
        if (match($0, /billing=[^(]*\([0-9]*\)/)) {
            s = substr($0, RSTART + 8, RLENGTH - 8)
            split(s, p, /[()]/)
            print qos "|" p[1] "|" p[2]
        }
    }')

declare -A LIMIT=() USED=()
while IFS='|' read -r q lim used; do
    [[ -z "$q" ]] && continue
    LIMIT[$q]=$lim
    USED[$q]=$used
done <<< "$USAGE"

fmt() {
    if $show_hours && [[ "$1" =~ ^-?[0-9]+$ ]]; then
        awk -v m="$1" 'BEGIN { printf "%.2f", m / 60 }'
    else
        printf '%s' "$1"
    fi
}

W=20
dash=$(printf -- '-%.0s' $(seq 1 $W))
if $show_hours; then unit=GPU-hours; else unit=GPU-minutes; fi
echo "QoS Usage ($unit)"
P=8
pdash=$(printf -- '-%.0s' $(seq 1 $P))
printf "%-${W}s | %-${W}s | %-${W}s | %-${W}s | %${P}s | %s\n" QoS Quota Used Remaining "Used %" Accounts
printf "%s-+-%s-+-%s-+-%s-+-%s-+-%s\n" "$dash" "$dash" "$dash" "$dash" "$pdash" "$dash"

while IFS='|' read -r qos accts; do
    lim=${LIMIT[$qos]:-}
    used=${USED[$qos]:-}
    if [[ -z "$lim" || -z "$used" ]]; then
        quota=unknown; used=unknown; rem=unknown; pct=unknown
    elif [[ "$lim" == N ]]; then
        quota=unlimited; rem=unlimited; pct=-
    else
        quota=$lim
        rem=$((lim - used))
        if (( lim > 0 )); then
            pct=$(awk -v u="$used" -v l="$lim" 'BEGIN { printf "%.1f%%", 100 * u / l }')
        else
            pct=-
        fi
    fi
    printf "%-${W}s | %-${W}s | %-${W}s | %-${W}s | %${P}s | %s\n" \
        "$qos" "$(fmt "$quota")" "$(fmt "$used")" "$(fmt "$rem")" "$pct" "$accts"
done <<< "$QOS_ACCTS"
