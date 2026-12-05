#!/usr/bin/env bash
# Print the Duke directory LDAP entry for each DCC user, plus their Unix groups.
# An argument containing @ is looked up by email or eduPersonPrincipalName
# (NetID@duke.edu) instead of NetID.
# Entries suppressed in the directory (e.g., FERPA) are reported as not found.
#
# Usage: ldap.sh [-a] <netid|email|eppn> [...]
#   -a  print every attribute of the entry instead of the summary

LDAP_HOST="ldaps://ldap.duke.edu"
LDAP_BASE="dc=duke,dc=edu"

# Summary fields as label:attribute, in display order. Multi-valued attributes
# are joined with commas.
FIELDS=(
  "Name:displayName"
  "NetID:uid"
  "Email:mail"
  "EPPN:eduPersonPrincipalName"
  "Affiliation:eduPersonPrimaryAffiliation"
  "Affiliations:eduPersonAffiliation"
  "Title:title"
  "Department:ou"
  "Company:duSAPCompanyDesc"
  "Phone:telephoneNumber"
  "UID:uidNumber"
  "GID:gidNumber"
  "Shell:loginShell"
)

usage() {
  echo "Usage: $0 [-a] <netid|email|eppn> [...]" >&2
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

# Print the summary fields of one LDIF entry.
summarize() {
  local entry="$1" field label attr value uid
  for field in "${FIELDS[@]}"; do
    label="${field%%:*}" attr="${field#*:}"
    value="$(awk -v a="$attr" 'tolower($0) ~ "^" tolower(a) ": " {sub(/^[^:]*: /, ""); v = v (v == "" ? "" : ", ") $0} END {print v}' <<< "$entry")"
    [[ -n "$value" ]] && printf '%-13s %s\n' "$label:" "$value"
  done
  uid="$(awk '/^uid: /{print $2; exit}' <<< "$entry")"
  if [[ -n "$uid" ]] && value="$(id -Gn "$uid" 2>/dev/null)"; then
    printf '%-13s %s\n' "Groups:" "$(tr ' ' '\n' <<< "$value" | sort | paste -sd, - | sed 's/,/, /g')"
  fi
}

first=1
for arg in "$@"; do
  # Validate before building the filter, so nothing can inject LDAP syntax.
  if [[ "$arg" == *@* ]]; then
    [[ "$arg" =~ ^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+$ ]] || { echo "Skipping invalid address: $arg" >&2; continue; }
    filter="(|(mail=${arg})(eduPersonPrincipalName=${arg}))"
  else
    [[ "$arg" =~ ^[a-z0-9]+$ ]] || { echo "Skipping invalid NetID: $arg" >&2; continue; }
    filter="(uid=${arg})"
  fi

  ldif="$(search "$filter")"
  [[ "$first" -eq 1 ]] || echo
  first=0
  if [[ -z "$ldif" ]]; then
    echo "$arg: not found (no entry, suppressed, or LDAP unreachable)"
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
