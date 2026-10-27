#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=quota-lab
check_sh "A new shop Pod was refused by the quota" '
  kubectl -n "$NS" get events --field-selector reason=FailedCreate -o jsonpath="{.items[*].message}" \
    | grep -Eq "failed quota|exceeded quota|must specify"
'
check_sh "shop still has available Pods" '(( $(jp deploy/shop "$NS" "{.status.availableReplicas}") >= 1 ))'

checks_done
