#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=psa-lab
check_eq "enforce=restricted" restricted jp namespace/psa-lab "" '{.metadata.labels.pod-security\.kubernetes\.io/enforce}'
check_sh "A new web Pod was rejected by PodSecurity" '
  kubectl -n "$NS" get events --field-selector reason=FailedCreate -o jsonpath="{.items[*].message}" \
    | grep -q "violates PodSecurity"
'

checks_done
