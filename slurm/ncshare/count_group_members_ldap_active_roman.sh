#!/bin/bash
# Count active users by institution using eduPersonPrincipalName domains.

set -euo pipefail

LDAP_HOST="ldap://ncshare-com-01.ncshare.org"
BASE_DN="dc=ncshare,dc=org"
ACTIVE_FILTER='(&(edupersonprincipalname=*)(uidnumber>=3000000))'

# The duke row counts only active Duke users in ROMAN_GROUP.
ROMAN_GROUP="roman-hlis"

ACCOUNTS=(
    duke
    arizona
    caltech
    chicago
    cmu
    jpl
    northeastern
    nyu
    osu
    pitt
    princeton
    stonybrook
    ucsc
    upenn
    washington
)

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

# The institution is the domain label that names an account, so
# jpl.nasa.gov maps to jpl. Otherwise it falls back to the label before the TLD.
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
        institution = labels[n_labels - 1]
        for (i = 1; i < n_labels; i++) {
            if (labels[i] in is_account) {
                institution = labels[i]
                break
            }
        }
        if (institution == "uchicago") {
            institution = "chicago"
        }
        if (institution != "") {
            print uid, institution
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

roman_ldif=$(ldapsearch -x -LLL -o ldif-wrap=no -H "$LDAP_HOST" -b "$BASE_DN" "(cn=$ROMAN_GROUP)" memberUid) \
    || { echo "error: ldapsearch for $ROMAN_GROUP failed (rc=$?)" >&2; exit 1; }

duke_roman=$(awk '
    NR == FNR {
        if ($2 == "duke") {
            duke[$1] = 1
        }
        next
    }
    /^memberUid:/ && ($2 in duke) && !seen[$2]++ { count++ }
    END { print count + 0 }
' <(printf '%s\n' "$active_users") - <<< "$roman_ldif")

# Size the first column to the longest institution name.
width=${#ACCOUNTS[0]}
for account in "${ACCOUNTS[@]}" "Institution"; do
    (( ${#account} > width )) && width=${#account}
done
rule=$(printf '%*s' "$width" '' | tr ' ' '-')

printf "%-*s %8s\n" "$width" "Institution" "Active"
printf "%-*s %8s\n" "$width" "$rule" "------"

total=0
for account in "${ACCOUNTS[@]}"; do
    count=$(awk -v account="$account" '$1 == account { print $2 }' <<< "$active_domains")
    count=${count:-0}
    if [[ "$account" == "duke" ]]; then
        count=$duke_roman
    fi

    total=$((total + count))

    printf "%-*s %8s\n" "$width" "$account" "$count"
done

printf "%-*s %8s\n" "$width" "$rule" "------"
printf "%-*s %8s\n" "$width" "TOTAL" "$total"
