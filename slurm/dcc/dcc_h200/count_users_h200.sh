#!/usr/bin/env bash
# Count the users of Slurm accounts matching one or more patterns, taken from
# associations. A user in several matching accounts is counted once in the total.
#
# Usage:
#   count_users_h200.sh [-a] [-l] pattern ...
#
# Patterns are shell globs (*, ?, [...]) matched against the whole account
# name. A <...> placeholder matches anything, so <labname>_h200_hp is the same
# as *_h200_hp. Quote patterns so the shell does not expand them.
#
#   -a  Also print the user count of each matching account.
#   -l  Also print the unique users, one per line.
#
# Examples:
#   count_users_h200.sh '<labname>_h200_hp'
#   count_users_h200.sh -a '*_h200_s' '*_h200_hp'
#   count_users_h200.sh chem_h200_hp

set -euo pipefail

per_account=false
list_users=false

usage() { sed -n '2,19p' "$0" | sed 's/^# \{0,1\}//'; }

while getopts ':alh' opt; do
    case "$opt" in
        a) per_account=true ;;
        l) list_users=true ;;
        h) usage; exit 0 ;;
        *) usage >&2; exit 1 ;;
    esac
done
shift $((OPTIND - 1))
[[ $# -eq 0 ]] && { usage >&2; exit 1; }

# <labname> -> *
patterns=()
for p in "$@"; do
    patterns+=("$(sed 's/<[^>]*>/*/g' <<< "$p")")
done

declare -A ACCT_USERS=() SEEN=() UNIQUE=()
while IFS='|' read -r acct user; do
    [[ -z "$acct" ]] && continue
    matched=false
    for p in "${patterns[@]}"; do
        # shellcheck disable=SC2053  # unquoted on purpose: glob match
        if [[ $acct == $p ]]; then matched=true; break; fi
    done
    $matched || continue
    # Account-level association: keeps empty accounts in the -a listing.
    [[ -v "ACCT_USERS[$acct]" ]] || ACCT_USERS[$acct]=0
    [[ -z "$user" || -v "SEEN[$acct|$user]" ]] && continue
    SEEN[$acct|$user]=1
    ACCT_USERS[$acct]=$((ACCT_USERS[$acct] + 1))
    UNIQUE[$user]=1
done < <(sacctmgr -nP show assoc format=account,user)

if [[ ${#ACCT_USERS[@]} -eq 0 ]]; then
    echo "Error: no accounts match: $*" >&2
    exit 1
fi

if $per_account; then
    mapfile -t accts < <(printf '%s\n' "${!ACCT_USERS[@]}" | sort)
    w=7
    for a in "${accts[@]}"; do (( ${#a} > w )) && w=${#a}; done
    printf "%-${w}s  %5s\n" Account Users
    for a in "${accts[@]}"; do
        printf "%-${w}s  %5d\n" "$a" "${ACCT_USERS[$a]}"
    done
    echo
fi

printf 'Accounts matched: %d\n' "${#ACCT_USERS[@]}"
printf 'Unique users:     %d\n' "${#UNIQUE[@]}"

if $list_users && [[ ${#UNIQUE[@]} -gt 0 ]]; then
    echo
    printf '%s\n' "${!UNIQUE[@]}" | sort
fi
