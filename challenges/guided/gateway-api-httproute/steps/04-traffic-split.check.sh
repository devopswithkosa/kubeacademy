#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=gw-lab
R=httproute/store

count() { local s; s=$(jp "$R" "$NS" "{range $1}x{end}"); echo "${#s}"; }

# Index of the rule whose backendRefs contain both store-v1 and store-v2.
split_rule() {
  local i n names
  n=$(count '.spec.rules[*]')
  for (( i = 0; i < n; i++ )); do
    names=" $(jp "$R" "$NS" "{.spec.rules[$i].backendRefs[*].name}") "
    if [[ "$names" == *" store-v1 "* && "$names" == *" store-v2 "* ]]; then echo "$i"; return 0; fi
  done
  return 1
}
# weight <rule> <service>  (default weight is 1)
weight() {
  local k m name w
  m=$(count ".spec.rules[$1].backendRefs[*]")
  for (( k = 0; k < m; k++ )); do
    name=$(jp "$R" "$NS" "{.spec.rules[$1].backendRefs[$k].name}")
    if [[ "$name" == "$2" ]]; then
      w=$(jp "$R" "$NS" "{.spec.rules[$1].backendRefs[$k].weight}"); echo "${w:-1}"; return 0
    fi
  done
  return 1
}

check_sh "A rule splits traffic between store-v1 and store-v2" 'split_rule'
check_sh "Split is 90% store-v1 / 10% store-v2" '
  i=$(split_rule) || exit 1
  w1=$(weight "$i" store-v1); w2=$(weight "$i" store-v2)
  (( w2 > 0 && w1 == 9 * w2 ))
'
check_sh "The x-canary header rule still goes to store-v2 only" '
  n=$(count ".spec.rules[*]")
  for (( i = 0; i < n; i++ )); do
    hn=$(jp "$R" "$NS" "{.spec.rules[$i].matches[*].headers[*].name}")
    if [[ " ${hn,,} " == *" x-canary "* ]]; then
      [[ "$(jp "$R" "$NS" "{.spec.rules[$i].backendRefs[*].name}")" == store-v2 ]] && exit 0
    fi
  done
  exit 1
'

checks_done
