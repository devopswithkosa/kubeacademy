#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=psa-lab
check_eq "Namespace still enforces restricted" restricted \
  jp namespace/psa-lab "" '{.metadata.labels.pod-security\.kubernetes\.io/enforce}'
check    "Rollout finished" wait_deploy "$NS" web 90s
check_sh "All desired web Pods are ready" '
  want=$(jp deploy/web "$NS" "{.spec.replicas}")
  [[ -n "$want" && "$(jp deploy/web "$NS" "{.status.readyReplicas}")" == "$want" &&
     "$(jp deploy/web "$NS" "{.status.updatedReplicas}")" == "$want" ]]
'

checks_done
