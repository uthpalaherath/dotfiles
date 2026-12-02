#!/usr/bin/env bash
# Remove the retired DCC H200 accounts (h200ea, <lab>_h200, <lab>_h200_r) and
# their user associations.
#
# Usage:
#   remove_old_h200_accounts.sh [-n|--dry-run] [-y|--yes] [account ...]
#
# With no account arguments, every old-style account is targeted. Passing
# account names limits the run to those (each must match the old naming).
#
# What it does:
#   1. Skips any account that still has pending or running jobs.
#   2. Moves users whose DefaultAccount is being removed to another account.
#      sacctmgr refuses to remove a user's default account. Preference order:
#      an existing non-H200 association, then the plain <lab> account derived
#      from the user's <lab>_h200* accounts (adding the association if the
#      user isn't on it yet), then <lab>_h200_hp/_s, then scavenger-h200.
#   3. Deletes each account, which removes all of its user associations.
#
# QoS <lab>_h200 is NOT deleted. The new <lab>_h200_hp and <lab>_h200_s
# accounts use it.

set -euo pipefail

DRY_RUN=false
ASSUME_YES=false
REQUESTED=()

usage() {
    sed -n '2,20p' "$0" | sed 's/^# \{0,1\}//'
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

# Old accounts: h200ea, <lab>_h200, <lab>_h200_r, parented directly under root.
# The root-parent check keeps out e.g. slurm-subaccount-testing_h200.
OLD_RE='^(h200ea|[A-Za-z0-9-]+_h200|[A-Za-z0-9-]+_h200_r)$'

run() {
    if $DRY_RUN; then
        printf '[dry-run]'
        printf ' %q' "$@"
        printf '\n'
    else
        printf '+'
        printf ' %q' "$@"
        printf '\n'
        "$@"
    fi
}

# account|user|parent for every association, fetched once.
ASSOCS=$(sacctmgr -nP show assoc format=account,user,parentname)

declare -A IS_OLD=()
declare -A ACCT_EXISTS=()
while IFS='|' read -r acct user parent; do
    [[ -z "$user" ]] && ACCT_EXISTS[$acct]=1
    if [[ -z "$user" && "$parent" == "root" && "$acct" =~ $OLD_RE ]]; then
        IS_OLD[$acct]=1
    fi
done <<< "$ASSOCS"

if [[ ${#REQUESTED[@]} -gt 0 ]]; then
    candidates=()
    for a in "${REQUESTED[@]}"; do
        if [[ -z "${IS_OLD[$a]:-}" ]]; then
            echo "Error: '$a' is not an existing old-style H200 account under root" >&2
            exit 1
        fi
        candidates+=("$a")
    done
elif [[ ${#IS_OLD[@]} -gt 0 ]]; then
    mapfile -t candidates < <(printf '%s\n' "${!IS_OLD[@]}" | sort)
else
    candidates=()
fi

if [[ ${#candidates[@]} -eq 0 ]]; then
    echo "No old H200 accounts found."
    exit 0
fi

# Accounts with active jobs are skipped. sacctmgr refuses to delete them anyway.
declare -A JOBS=()
while read -r acct; do
    JOBS[$acct]=$(( ${JOBS[$acct]:-0} + 1 ))
done < <(squeue -h -o '%a' -t PENDING,RUNNING,SUSPENDED,CONFIGURING,COMPLETING,REQUEUED,RESIZING)

declare -A DELETE=()
targets=()
busy=()
for a in "${candidates[@]}"; do
    if [[ -n "${JOBS[$a]:-}" ]]; then
        busy+=("$a")
    else
        DELETE[$a]=1
        targets+=("$a")
    fi
done

# Per-user association lists and per-account user counts.
declare -A USER_ACCTS=()
declare -A NUSERS=()
while IFS='|' read -r acct user parent; do
    [[ -z "$user" ]] && continue
    USER_ACCTS[$user]+="$acct "
    if [[ -n "${DELETE[$acct]:-}" ]]; then
        NUSERS[$acct]=$(( ${NUSERS[$acct]:-0} + 1 ))
    fi
done <<< "$ASSOCS"

# Prints the new default account. A leading '+' means the user has no
# association on it yet and one must be added first.
pick_default() {
    local user="$1" a lab
    local -a other=() hp_s=() scav=() labs=()
    for a in ${USER_ACCTS[$user]}; do
        if [[ "$a" =~ ^(.+)_h200(_r|_hp|_s)?$ && "${BASH_REMATCH[1]}" != "scavenger" ]]; then
            labs+=("${BASH_REMATCH[1]}")
        fi
        [[ -n "${DELETE[$a]:-}" || -n "${IS_OLD[$a]:-}" ]] && continue
        case "$a" in
            scavenger-h200) scav+=("$a") ;;
            *_h200_hp|*_h200_s) hp_s+=("$a") ;;
            *) other+=("$a") ;;
        esac
    done
    if [[ ${#other[@]} -gt 0 ]]; then
        printf '%s\n' "${other[@]}" | sort | head -n1
        return
    fi
    for lab in $(printf '%s\n' "${labs[@]}" | sed '/^$/d' | sort -u); do
        if [[ -n "${ACCT_EXISTS[$lab]:-}" ]]; then
            echo "+$lab"
            return
        fi
    done
    for a in $(printf '%s\n' "${hp_s[@]}" "${scav[@]}" | sed '/^$/d'); do
        echo "$a"
        return
    done
}

default_moves=()
orphans=()
while IFS='|' read -r user def; do
    [[ -z "$def" || -z "${DELETE[$def]:-}" ]] && continue
    new=$(pick_default "$user")
    if [[ -n "$new" ]]; then
        default_moves+=("$user|$def|$new")
    else
        orphans+=("$user|$def")
    fi
done < <(sacctmgr -nP show user format=user,defaultaccount)

# Users who end up with no associations at all (default or not).
no_assoc=()
for user in "${!USER_ACCTS[@]}"; do
    left=0
    for a in ${USER_ACCTS[$user]}; do
        if [[ -z "${DELETE[$a]:-}" ]]; then
            left=1
            break
        fi
    done
    (( left )) || no_assoc+=("$user")
done

# ---- Plan ----
total_users=0
echo "Accounts to delete (${#targets[@]}):"
for a in "${targets[@]}"; do
    printf '  %-32s %4d user assoc(s)\n' "$a" "${NUSERS[$a]:-0}"
    total_users=$(( total_users + ${NUSERS[$a]:-0} ))
done
echo "  total user associations removed: $total_users"

if [[ ${#busy[@]} -gt 0 ]]; then
    echo
    echo "Skipped, active jobs (rerun after they finish):"
    for a in "${busy[@]}"; do
        printf '  %-32s %4d job(s)\n' "$a" "${JOBS[$a]}"
    done
fi

if [[ ${#default_moves[@]} -gt 0 ]]; then
    echo
    echo "DefaultAccount changes:"
    for m in "${default_moves[@]}"; do
        IFS='|' read -r user old new <<< "$m"
        if [[ "$new" == +* ]]; then
            printf '  %-10s %s -> %s (adds association)\n' "$user" "$old" "${new#+}"
        else
            printf '  %-10s %s -> %s\n' "$user" "$old" "$new"
        fi
    done
fi

if [[ ${#orphans[@]} -gt 0 ]]; then
    echo
    echo "WARNING: no remaining account to use as default (sacctmgr may refuse these deletes):"
    for m in "${orphans[@]}"; do
        IFS='|' read -r user old <<< "$m"
        printf '  %-10s default %s\n' "$user" "$old"
    done
fi

if [[ ${#no_assoc[@]} -gt 0 ]]; then
    echo
    echo "Users left with no associations (${#no_assoc[@]}):"
    printf '%s\n' "${no_assoc[@]}" | sort | paste -sd' ' | fold -s -w 76 | sed 's/^/  /'
fi
echo

if [[ ${#targets[@]} -eq 0 ]]; then
    echo "Nothing to delete."
    exit 0
fi

if ! $DRY_RUN && ! $ASSUME_YES; then
    read -r -p "Proceed with these changes? Type 'yes' to continue: " reply
    [[ "$reply" == "yes" ]] || { echo "Aborted."; exit 1; }
fi

# ---- Apply ----
failed=()
for m in "${default_moves[@]}"; do
    IFS='|' read -r user old new <<< "$m"
    if [[ "$new" == +* ]]; then
        new=${new#+}
        if ! run sacctmgr -i add user name="$user" account="$new"; then
            failed+=("assoc:$user/$new")
            continue
        fi
    fi
    run sacctmgr -i modify user where name="$user" set defaultaccount="$new" \
        || failed+=("default:$user")
done

for a in "${targets[@]}"; do
    run sacctmgr -i delete account name="$a" || failed+=("account:$a")
done

if [[ ${#failed[@]} -gt 0 ]]; then
    echo
    echo "Failed (${#failed[@]}): ${failed[*]}" >&2
    exit 1
fi
