#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=gw-lab
R=httproute/store

count() { local s; s=$(jp "$R" "$NS" "{range $1}x{end}"); echo "${#s}"; }

# Index of the rule that has ONE match with path /api AND header x-canary.
canary_rule() {
  local i j n m hn pv pt
  n=$(count '.spec.rules[*]')
  for (( i = 0; i < n; i++ )); do
    m=$(count ".spec.rules[$i].matches[*]")
    for (( j = 0; j < m; j++ )); do
      hn=$(jp "$R" "$NS" "{.spec.rules[$i].matches[$j].headers[*].name}")
      pv=$(jp "$R" "$NS" "{.spec.rules[$i].matches[$j].path.value}")
      pt=$(jp "$R" "$NS" "{.spec.rules[$i].matches[$j].path.type}")
      if [[ " ${hn,,} " == *" x-canary "* && ( "$pv" == /api || "$pv" == /api/ ) && "$pt" == PathPrefix ]]; then
        echo "$i"; return 0
      fi
    done
  done
  return 1
}

check    "HTTPRoute store exists"                kubectl -n "$NS" get httproute store
check_match "Attached to Gateway lab-gw" '(^| )lab-gw( |$)' jp "$R" "$NS" '{.spec.parentRefs[*].name}'
check_match "Hostname store.lab.local" 'store\.lab\.local' jp "$R" "$NS" '{.spec.hostnames[*]}'
check_sh "A rule matches PathPrefix /api AND header x-canary" 'canary_rule'
check_sh "That rule sends x-canary=true to store-v2 only" '
  i=$(canary_rule) || exit 1
  [[ "$(jp "$R" "$NS" "{.spec.rules[$i].matches[*].headers[*].value}")" == *true* ]] &&
  [[ "$(jp "$R" "$NS" "{.spec.rules[$i].backendRefs[*].name}")" == store-v2 ]]
'
check_sh "Another rule sends the rest to store-v1" '
  c=$(canary_rule) || exit 1
  n=$(count ".spec.rules[*]")
  for (( i = 0; i < n; i++ )); do
    (( i == c )) && continue
    [[ " $(jp "$R" "$NS" "{.spec.rules[$i].backendRefs[*].name}") " == *" store-v1 "* ]] && exit 0
  done
  exit 1
'

checks_done
