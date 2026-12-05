#!/usr/bin/env bash
# Print the email address for each DCC NetID, one per line, in argument order.
# Uses the mail attribute from Duke's directory LDAP, which covers affiliates
# whose address is not <netid>@duke.edu. Falls back to <netid>@duke.edu when
# the entry is suppressed (e.g., FERPA) or LDAP is unreachable.
#
# Usage: get_email_address.sh <netid> [<netid> ...]

LDAP_HOST="ldaps://ldap.duke.edu"
LDAP_BASE="dc=duke,dc=edu"

if [[ $# -eq 0 ]]; then
  echo "Usage: $0 <netid> [<netid> ...]" >&2
  exit 1
fi

for netid in "$@"; do
  # NetIDs are lowercase alphanumeric; anything else is not looked up.
  email=""
  if [[ "$netid" =~ ^[a-z0-9]+$ ]]; then
    email="$(timeout 15 ldapsearch -LLL -x -o ldif-wrap=no -H "$LDAP_HOST" \
      -b "$LDAP_BASE" "(uid=${netid})" mail 2>/dev/null \
      | awk '/^mail: /{print $2; exit}')"
  fi
  echo "${email:-${netid}@duke.edu}"
done
