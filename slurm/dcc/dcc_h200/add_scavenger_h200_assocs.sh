#!/usr/bin/env bash
# Add the missing partition=scavenger-h200 associations for existing users of
# the <lab>_h200_s and <lab>_h200_hp accounts.
#
# Usage:
#   add_scavenger_h200_assocs.sh [-n|--dry-run] [-y|--yes] [account|lab ...]
#
# With no arguments, every <lab>_h200_s and <lab>_h200_hp account is checked.
# Arguments limit the run to those accounts. A bare <lab> expands to both
# <lab>_h200_s and <lab>_h200_hp.
#
# For each user with a plain (partition-less) association on one of these
# accounts and no (user, account, scavenger-h200) association yet, it runs
#   sacctmgr -i add user <u> account=<acct> partition=scavenger-h200 \
#       GrpTRES=gres/gpu=8 MaxWall=2-0

set -euo pipefail

PARTITION=scavenger-h200
LIMITS=(GrpTRES=gres/gpu=8 MaxWall=2-0)
ACCT_RE='^[A-Za-z0-9-]+_h200_(s|hp)$'

DRY_RUN=false
ASSUME_YES=false
REQUESTED=()

usage() {
    sed -n '2,16p' "$0" | sed 's/^# \{0,1\}//'
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        -n|--dry-run) DRY_RUN=true ;;
        -y|--yes) ASSUME_YES=true ;;
        -h|--help) usage; exit 0 ;;
        -*) echo "Error: unknown option: $1" >&2; usage >&2; exit 1 ;;
        *) REQUESTED+=("$1") ;;
    esac
    shift
done

run() {
    if $DRY_RUN; then
        printf '[dry-run]'
    else
        printf '+'
    fi
    printf ' %q' "$@"
    printf '\n'
    $DRY_RUN || "$@"
}

# account|user|partition for every association, fetched once.
ASSOCS=$(sacctmgr -nP show assoc format=account,user,partition)

declare -A IS_H200=()
declare -A PLAIN=()      # "user|account" with a partition-less association
declare -A HAS_SCAV=()   # "user|account" already on scavenger-h200
while IFS='|' read -r acct user part; do
    [[ "$acct" =~ $ACCT_RE ]] || continue
    if [[ -z "$user" ]]; then
        IS_H200[$acct]=1
    elif [[ -z "$part" ]]; then
        PLAIN["$user|$acct"]=1
    elif [[ "$part" == "$PARTITION" ]]; then
        HAS_SCAV["$user|$acct"]=1
    fi
done <<< "$ASSOCS"

declare -A SELECTED=()
if [[ ${#REQUESTED[@]} -gt 0 ]]; then
    for a in "${REQUESTED[@]}"; do
        if [[ -n "${IS_H200[$a]:-}" ]]; then
            SELECTED[$a]=1
        elif [[ -n "${IS_H200[${a}_h200_s]:-}${IS_H200[${a}_h200_hp]:-}" ]]; then
            [[ -n "${IS_H200[${a}_h200_s]:-}" ]] && SELECTED[${a}_h200_s]=1
            [[ -n "${IS_H200[${a}_h200_hp]:-}" ]] && SELECTED[${a}_h200_hp]=1
        else
            echo "Error: '$a' is not an existing <lab>_h200_s/_hp account or lab" >&2
            exit 1
        fi
    done
else
    for a in "${!IS_H200[@]}"; do
        SELECTED[$a]=1
    done
fi

if [[ ${#SELECTED[@]} -eq 0 ]]; then
    echo "No <lab>_h200_s or <lab>_h200_hp accounts found."
    exit 0
fi

todo=()
for key in "${!PLAIN[@]}"; do
    acct=${key#*|}
    [[ -n "${SELECTED[$acct]:-}" && -z "${HAS_SCAV[$key]:-}" ]] && todo+=("$key")
done

if [[ ${#todo[@]} -eq 0 ]]; then
    echo "All users on the selected accounts already have a $PARTITION association."
    exit 0
fi

# Sort by account, then user.
mapfile -t todo < <(printf '%s\n' "${todo[@]}" | sort -t'|' -k2,2 -k1,1)

# ---- Plan ----
echo "Associations to add (partition=$PARTITION ${LIMITS[*]}): ${#todo[@]}"
prev=
for key in "${todo[@]}"; do
    IFS='|' read -r user acct <<< "$key"
    if [[ "$acct" != "$prev" ]]; then
        echo "  $acct:"
        prev=$acct
    fi
    echo "    $user"
done
echo

if ! $DRY_RUN && ! $ASSUME_YES; then
    read -r -p "Proceed? Type 'yes' to continue: " reply
    [[ "$reply" == "yes" ]] || { echo "Aborted."; exit 1; }
fi

# ---- Apply ----
failed=()
for key in "${todo[@]}"; do
    IFS='|' read -r user acct <<< "$key"
    run sacctmgr -i add user "$user" account="$acct" partition="$PARTITION" "${LIMITS[@]}" \
        || failed+=("$user/$acct")
done

if [[ ${#failed[@]} -gt 0 ]]; then
    echo
    echo "Failed (${#failed[@]}): ${failed[*]}" >&2
    exit 1
fi
