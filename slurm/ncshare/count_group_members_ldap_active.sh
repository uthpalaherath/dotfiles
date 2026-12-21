#!/bin/bash
# Count active users by institution using eduPersonPrincipalName domains.

set -euo pipefail

LDAP_HOST="ldap://ncshare-com-01.ncshare.org"
BASE_DN="dc=ncshare,dc=org"
ACTIVE_FILTER='(&(edupersonprincipalname=*)(uidnumber>=3000000))'
H200_HP_ACCOUNTS="duke unc ncsu ncat uncc wssu nccu davidson uncfsu"

ACCOUNTS=(
    "appstate"
    "campbell"
    "catawba"
    "chowan"
    "davidson"
    "duke"
    "ecu"
    "elon"
    "guilford"
    "meredith"
    "ncat"
    "nccu"
    "ncssm"
    "ncsu"
    "unc"
    "uncc"
    "uncfsu"
    "uncp"
    "uncw"
    "wcu"
    "wfu"
    "wssu"
)

get_h200_group() {
    local account="$1"
    case "$account" in
        uncc) echo "charlotte_h200" ;;
        uncfsu) echo "fsu_h200" ;;
        *) echo "${account}_h200" ;;
    esac
}

get_h200_hp_group() {
    local account="$1"
    case "$account" in
        uncc) echo "charlotte_h200_hp" ;;
        uncfsu) echo "fsu_h200_hp" ;;
        *) echo "${account}_h200_hp" ;;
    esac
}

count_active_group_members() {
    local group="$1"

    ldapsearch -x -H "$LDAP_HOST" -b "$BASE_DN" "(cn=$group)" memberUid | awk '
        NR == FNR {
            active[$1] = 1
            next
        }
        /^memberUid:/ {
            uid = $2
            if (active[uid] && !seen[uid]++) {
                count++
            }
        }
        END { print count + 0 }
    ' <(awk '{ print $1 }' <<< "$active_users") -
}

# Without this check, a failed search (e.g. rc=4, size limit exceeded) makes
# set -e exit silently with no output.
active_ldif=$(ldapsearch -x -o ldif-wrap=no -H "$LDAP_HOST" -b "$BASE_DN" "$ACTIVE_FILTER" uid edupersonprincipalname) \
    || { echo "error: ldapsearch failed (rc=$?; 4 = size limit exceeded)" >&2; exit 1; }

# Keep only users whose email domain names an account, e.g., ad.nccu.edu
# maps to nccu. Users from other institutions are dropped.
active_users=$(awk -v accounts="${ACCOUNTS[*]}" '
    BEGIN {
        IGNORECASE = 1
        n = split(accounts, names, " ")
        for (i = 1; i <= n; i++) {
            is_account[names[i]] = 1
        }
    }
    /^uid:/ { uid = $2 }
    /^edupersonprincipalname:/ && $0 !~ /orig$/ {
        eppn = $2
    }
    /^$/ { emit_record(); uid = ""; eppn = "" }
    END { emit_record() }
    function emit_record() {
        if (uid == "" || eppn == "") {
            return
        }
        split(eppn, email_parts, "@")
        domain = email_parts[length(email_parts)]
        n_labels = split(tolower(domain), labels, ".")
        for (i = 1; i < n_labels; i++) {
            if (labels[i] in is_account) {
                print uid, labels[i]
                return
            }
        }
    }
' <<< "$active_ldif")

active_domains=$(awk '
    { count[$2]++ }
    END {
        for (institution in count) {
            print institution, count[institution]
        }
    }
' <<< "$active_users")

printf "%-11s %8s %8s %8s\n" "Institution" "Active" "h200" "h200_hp"
printf "%-11s %8s %8s %8s\n" "-----------" "------" "----" "-------"

total=0
total_h200=0
total_h200_hp=0
for account in "${ACCOUNTS[@]}"; do
    count=$(awk -v account="$account" '$1 == account { print $2 }' <<< "$active_domains")
    count=${count:-0}

    h200_count=$(count_active_group_members "$(get_h200_group "$account")")

    if [[ " $H200_HP_ACCOUNTS " =~ " $account " ]]; then
        h200_hp_count=$(count_active_group_members "$(get_h200_hp_group "$account")")
        total_h200_hp=$((total_h200_hp + h200_hp_count))
    else
        h200_hp_count="-"
    fi

    total=$((total + count))
    total_h200=$((total_h200 + h200_count))

    printf "%-11s %8s %8s %8s\n" "$account" "$count" "$h200_count" "$h200_hp_count"
done

printf "%-11s %8s %8s %8s\n" "-----------" "------" "----" "-------"
printf "%-11s %8s %8s %8s\n" "TOTAL" "$total" "$total_h200" "$total_h200_hp"
