#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=priority-lab
check_eq "payments uses priorityClassName lab-critical" lab-critical \
  jp deploy/payments "$NS" '{.spec.template.spec.priorityClassName}'
check    "payments rollout finished" wait_deploy "$NS" payments 90s
check_sh "Running payments Pods have priority 1000000" '
  kubectl -n "$NS" get pods -l app=payments --field-selector=status.phase=Running \
    -o jsonpath="{.items[*].spec.priority}" | grep -qw 1000000
'
check_eq "Only 1 batch Pod is still available (the other was preempted)" 1 \
  jp deploy/batch "$NS" '{.status.availableReplicas}'

checks_done
