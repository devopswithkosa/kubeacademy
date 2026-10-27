#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=sidecar-lab
check_match "batch-native has a native sidecar (initContainer with restartPolicy Always)" 'Always' \
  jp job/batch-native "$NS" '{.spec.template.spec.initContainers[*].restartPolicy}'
check_eq    "batch-native completed successfully" 1 \
  jp job/batch-native "$NS" '{.status.succeeded}'
check_sh    "The broken Job batch-regular is gone" '! kubectl -n "$NS" get job batch-regular'

checks_done
