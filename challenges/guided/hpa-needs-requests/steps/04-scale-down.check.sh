#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=hpa-lab
check_eq "scaleDown stabilizationWindowSeconds is 60" 60 \
  jp hpa/web "$NS" '{.spec.behavior.scaleDown.stabilizationWindowSeconds}'
check_sh "No busybox load generator is left running" '
  ! kubectl -n "$NS" get pods \
      -o jsonpath="{range .items[*]}{.metadata.deletionTimestamp}|{.spec.containers[0].image}{\"\\n\"}{end}" |
    grep -q "^|busybox"
'

checks_done
