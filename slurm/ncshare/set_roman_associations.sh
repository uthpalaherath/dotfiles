#!/bin/bash
# Give Roman HLIS tier group members a roman-hlis partition association under their
# institution's Slurm account, with limits from their highest tier, and make
# that account their default. Run set_slurm_associations.sh first, which adds
# the institutional association.
#
# The roman-hlis-production partition needs no association of its own. Jobs
# there fall back to the institutional association, so they run without the
# tier limits, and AllowGroups=roman-hlis-production keeps everyone else out.
# Usage:
# ./set_roman_associations.sh [-n|--dry-run]

set -uo pipefail
SACCTMGR="sacctmgr --immediate"
case "${1:-}" in
    "") ;;
    -n|--dry-run) SACCTMGR="echo would run: sacctmgr" ;;
    *) echo "usage: ${0##*/} [-n|--dry-run]" >&2; exit 2 ;;
esac

PARTITION="roman-hlis"

# The Unix group and the Slurm account share a name. duke is first so staff in
# several institution groups get their duke account.
INSTITUTIONS=(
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

for user in $(getent group roman-hlis roman-hlis-production | cut -d: -f4 | tr ',' '\n' | sort -u); do
    groups=" $(id -nG "$user" 2>/dev/null) "

    account=""
    for inst in "${INSTITUTIONS[@]}"; do
        if [[ "$groups" == *" $inst "* ]]; then
            account=$inst
            break
        fi
    done
    if [ -z "$account" ]; then
        echo "warning: $user is in no institution group, skipping" >&2
        continue
    fi

    if [[ "$groups" == *" roman-hlis-production "* ]]; then
        limits="GrpTRES=cpu=-1,mem=-1 MaxWall=7-00:00:00"
    else
        limits="GrpTRES=cpu=1000,mem=2000000M MaxWall=2-00:00:00"
    fi

    if ! sacctmgr -nP show assoc where user="$user" account="$account" format=Partition | grep -qx ''; then
        echo "warning: $user has no $account association, run set_slurm_associations.sh first" >&2
        continue
    fi
    if [ -z "$(sacctmgr -nP show assoc where user="$user" account="$account" partition="$PARTITION")" ]; then
        $SACCTMGR add user "$user" account="$account" partition="$PARTITION"
    fi
    # Reapplied every run, so a tier change takes effect.
    $SACCTMGR modify user name="$user" account="$account" partition="$PARTITION" set $limits

    # Set default account to the institution
    if [ "$(sacctmgr -nP show user "$user" format=DefaultAccount)" != "$account" ]; then
        $SACCTMGR modify user name="$user" set DefaultAccount="$account"
    fi
done
