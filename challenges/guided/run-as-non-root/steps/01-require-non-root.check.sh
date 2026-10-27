#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=nonroot-lab
check_match "runAsNonRoot is true (Pod or container level)" 'true' \
  jp deploy/web "$NS" '{.spec.template.spec.securityContext.runAsNonRoot}{.spec.template.spec.containers[0].securityContext.runAsNonRoot}'
check_sh "A new Pod is blocked with CreateContainerConfigError" '
  kubectl -n "$NS" get pods -l app=web \
    -o jsonpath="{.items[*].status.containerStatuses[*].state.waiting.reason}" | grep -q CreateContainerConfigError
'

checks_done
