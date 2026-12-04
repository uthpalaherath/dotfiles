#!/usr/bin/env bash
# List the users of each lab's <lab>_h200_s (shared) and <lab>_h200_hp (high
# priority) accounts, taken from Slurm associations.
#
# Usage:
#   get_users_h200.sh [lab ...]
#
# With no arguments, every lab with an H200 account is listed.

set -euo pipefail

LAB_W=20
ACCT_W=45

case "${1:-}" in
    -h|--help) sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    -*) echo "Usage: $0 [lab ...]" >&2; exit 1 ;;
esac

# lab|type|users, users comma-separated. type is s or hp. Accounts with no
# users still produce a line so the lab is listed.
ROWS=$(sacctmgr -nP show assoc format=account,user | awk -F'|' '
    match($1, /_h200_(s|hp)$/) {
        lab = substr($1, 1, RSTART - 1)
        type = substr($1, RSTART + 6)
        key = lab "|" type
        if (!(key in users)) users[key] = ""
        if ($2 != "" && !((key, $2) in seen)) {
            seen[key, $2] = 1
            users[key] = (users[key] == "") ? $2 : users[key] ", " $2
        }
    }
    END { for (k in users) print k "|" users[k] }')

declare -A USERS=() LABS=()
while IFS='|' read -r lab type users; do
    [[ -z "$lab" ]] && continue
    LABS[$lab]=1
    # Sort each user list.
    USERS[$lab|$type]=$(tr ',' '\n' <<< "$users" | sed 's/^ *//; /^$/d' | sort | paste -sd, | sed 's/,/, /g')
done <<< "$ROWS"

if [[ $# -gt 0 ]]; then
    labs=()
    for l in "$@"; do
        l=${l%_h200_s}; l=${l%_h200_hp}
        if [[ -z "${LABS[$l]:-}" ]]; then
            echo "Error: no ${l}_h200_s or ${l}_h200_hp account found" >&2
            exit 1
        fi
        labs+=("$l")
    done
else
    mapfile -t labs < <(printf '%s\n' "${!LABS[@]}" | sort)
fi

# Wrap a ", "-separated list to the given width, one line per output line.
wrap() {
    awk -v text="$1" -v width="$2" 'BEGIN {
        if (text == "") { print ""; exit }
        n = split(text, items, /, /)
        line = ""
        for (i = 1; i <= n; i++) {
            item = items[i]
            cand = line (line == "" ? "" : ", ") item
            if (length(cand) <= width) { line = cand; continue }
            if (line != "") print line
            while (length(item) > width) { print substr(item, 1, width); item = substr(item, width + 1) }
            line = item
        }
        print line
    }'
}

# Mark a missing account with "-" so it is distinct from an account with no users.
cell() {
    if [[ -v "USERS[$1]" ]]; then
        printf '%s' "${USERS[$1]}"
    else
        printf -- '-'
    fi
}

row() {
    local a b c i max
    mapfile -t a < <(wrap "$1" "$LAB_W")
    mapfile -t b < <(wrap "$2" "$ACCT_W")
    mapfile -t c < <(wrap "$3" "$ACCT_W")
    max=${#a[@]}
    (( ${#b[@]} > max )) && max=${#b[@]}
    (( ${#c[@]} > max )) && max=${#c[@]}
    for ((i = 0; i < max; i++)); do
        printf "%-${LAB_W}s | %-${ACCT_W}s | %-${ACCT_W}s\n" "${a[i]:-}" "${b[i]:-}" "${c[i]:-}"
    done
}

printf "%-${LAB_W}s | %-${ACCT_W}s | %-${ACCT_W}s\n" Labgroup "Shared Users" "High Priority Users"
printf "%s-+-%s-+-%s\n" "$(printf -- '-%.0s' $(seq 1 $LAB_W))" \
    "$(printf -- '-%.0s' $(seq 1 $ACCT_W))" "$(printf -- '-%.0s' $(seq 1 $ACCT_W))"

for lab in "${labs[@]}"; do
    row "$lab" "$(cell "$lab|s")" "$(cell "$lab|hp")"
done
