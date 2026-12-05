#!/usr/bin/env bash
# Print the NCShare LDAP entry for each user: identity, Unix account, SSH keys
# and group memberships. An argument containing @ is looked up by email or
# eduPersonPrincipalName (e.g., NetID@duke.edu) instead of username.
#
# Usage: ldap.sh [-a] <username|email|eppn> [...]
#   -a  print every attribute of the entry, operational ones included

LDAP_HOST="ldap://ncshare-com-01.ncshare.org"
LDAP_BASE="dc=ncshare,dc=org"

# Summary fields as label:attribute, in display order. Multi-valued attributes
# are joined with commas.
FIELDS=(
  "Name:cn"
  "Username:uid"
  "Email:mail"
  "EPPN:eduPersonPrincipalName"
  "UID:uidNumber"
  "GID:gidNumber"
  "Home:homeDirectory"
  "Shell:loginShell"
)

usage() {
  echo "Usage: $0 [-a] <username|email|eppn> [...]" >&2
  exit 1
}

all=0
while getopts "a" opt; do
  case "$opt" in
    a) all=1 ;;
    *) usage ;;
  esac
done
shift $((OPTIND - 1))
[[ $# -eq 0 ]] && usage

# ldapsearch output with base64 values ("attr:: ...") decoded to "attr: ...".
search() {
  local line
  timeout 15 ldapsearch -LLL -x -o ldif-wrap=no -H "$LDAP_HOST" -b "$LDAP_BASE" "$@" 2>/dev/null \
    | while IFS= read -r line; do
        if [[ "$line" == *":: "* ]]; then
          printf '%s: %s\n' "${line%%:: *}" "$(base64 -d <<< "${line#*:: }" 2>/dev/null)"
        else
          printf '%s\n' "$line"
        fi
      done
}

# All values of an attribute in one LDIF entry, one per line.
values() {
  awk -v a="$1" 'tolower($0) ~ "^" tolower(a) ": " {sub(/^[^:]*: /, ""); print}' <<< "$2"
}

# 20250425215143Z -> 2025-04-25 21:51 UTC
format_time() {
  sed -E 's/^([0-9]{4})([0-9]{2})([0-9]{2})([0-9]{2})([0-9]{2}).*/\1-\2-\3 \4:\5 UTC/' <<< "$1"
}

# Print the summary of one LDIF entry.
summarize() {
  local entry="$1" field label attr value uid gid
  for field in "${FIELDS[@]}"; do
    label="${field%%:*}" attr="${field#*:}"
    value="$(values "$attr" "$entry" | awk '{v = v (NR > 1 ? ", " : "") $0} END {print v}')"
    [[ -n "$value" ]] && printf '%-14s %s\n' "$label:" "$value"
  done

  gid="$(values gidNumber "$entry" | head -1)"
  if [[ -n "$gid" ]]; then
    value="$(search "(&(objectClass=posixGroup)(gidNumber=${gid}))" cn | awk '/^cn: /{print $2; exit}')"
    [[ -n "$value" ]] && printf '%-14s %s\n' "Primary group:" "$value"
  fi

  uid="$(values uid "$entry" | head -1)"
  if [[ -n "$uid" ]]; then
    value="$(search "(&(objectClass=posixGroup)(memberUid=${uid}))" cn | awk '/^cn: /{print $2}' | sort | awk '{v = v (NR > 1 ? ", " : "") $0} END {print v}')"
    printf '%-14s %s\n' "Groups:" "${value:-none}"
  fi

  value="$(values createTimestamp "$entry")"
  [[ -n "$value" ]] && printf '%-14s %s\n' "Created:" "$(format_time "$value")"
  value="$(values modifyTimestamp "$entry")"
  [[ -n "$value" ]] && printf '%-14s %s\n' "Modified:" "$(format_time "$value")"

  # SSH keys as "type comment", one per line under the count.
  value="$(values sshPublicKey "$entry")"
  if [[ -n "$value" ]]; then
    printf '%-14s %s\n' "SSH keys:" "$(grep -c . <<< "$value")"
    awk '{c = ""; for (i = 3; i <= NF; i++) c = c " " $i; printf "  %s%s\n", $1, c}' <<< "$value"
  else
    printf '%-14s %s\n' "SSH keys:" "0"
  fi
}

first=1
for arg in "$@"; do
  # Validate before building the filter, so nothing can inject LDAP syntax.
  if [[ "$arg" == *@* ]]; then
    [[ "$arg" =~ ^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+$ ]] || { echo "Skipping invalid address: $arg" >&2; continue; }
    filter="(|(mail=${arg})(eduPersonPrincipalName=${arg}))"
  else
    [[ "$arg" =~ ^[a-z0-9._-]+$ ]] || { echo "Skipping invalid username: $arg" >&2; continue; }
    filter="(uid=${arg})"
  fi
  # Only person entries, so a group with the same cn is not returned.
  filter="(&(objectClass=posixAccount)${filter})"

  if [[ "$all" -eq 1 ]]; then
    ldif="$(search "$filter" '*' '+')"
  else
    ldif="$(search "$filter" '*' createTimestamp modifyTimestamp)"
  fi
  [[ "$first" -eq 1 ]] || echo
  first=0
  if [[ -z "$ldif" ]]; then
    echo "$arg: not found (no entry, or LDAP unreachable)"
    continue
  fi
  if [[ "$all" -eq 1 ]]; then
    echo "$ldif"
    continue
  fi

  # An email can match more than one entry. LDIF separates entries with a blank line.
  entries=()
  entry=""
  while IFS= read -r line; do
    if [[ -z "$line" ]]; then
      [[ -n "$entry" ]] && entries+=("$entry")
      entry=""
    else
      entry+="$line"$'\n'
    fi
  done <<< "$ldif"
  [[ -n "$entry" ]] && entries+=("$entry")

  for i in "${!entries[@]}"; do
    [[ "$i" -gt 0 ]] && echo
    summarize "${entries[$i]}"
  done
done
