#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

P=priorityclass/$PC

check    "PriorityClass '$PC' exists"              kubectl get "$P"
check_eq "Value is $TARGET (one less than $TOP_PC's $TOP)" "$TARGET"  jp "$P" "" '{.value}'
check_sh "$PC exists and is not the global default" '
  kubectl get "$P" && [[ "$(jp "$P" "" "{.globalDefault}")" != true ]]
'
check_eq "report-generator uses priorityClassName $PC" "$PC" \
  jp deploy/report-generator "$NS" '{.spec.template.spec.priorityClassName}'
guard    "Rollout is complete"                    wait_deploy "$NS" report-generator 90s
check_sh "A Pod runs with priority $TARGET and is Ready" '
  kubectl -n "$NS" get pods -l app=report-generator \
    -o jsonpath="{range .items[*]}{.spec.priority} {.status.conditions[?(@.type==\"Ready\")].status}{\"\\n\"}{end}" |
    grep -q "^$TARGET True$"
'

checks_done
