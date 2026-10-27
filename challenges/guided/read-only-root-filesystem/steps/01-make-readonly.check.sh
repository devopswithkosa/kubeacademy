#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=readonly-lab
check_eq "readOnlyRootFilesystem is true" true \
  jp deploy/web "$NS" '{.spec.template.spec.containers[0].securityContext.readOnlyRootFilesystem}'
check_sh "A new Pod is crashing on the read-only filesystem" '
  kubectl -n "$NS" get pods -l app=web --no-headers | grep -Eq "CrashLoopBackOff|Error" ||
  kubectl -n "$NS" get pods -l app=web -o jsonpath="{.items[*].status.containerStatuses[*].restartCount}" | grep -Eq "[1-9]"
'

checks_done
