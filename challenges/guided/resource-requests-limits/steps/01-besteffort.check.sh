#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=qos-lab
check    "Pod be exists"                   kubectl -n "$NS" get pod be
check_eq "Pod be has no resources set" ""  jp pod/be "$NS" '{.spec.containers[*].resources.requests}{.spec.containers[*].resources.limits}'
check_eq "Pod be is BestEffort" BestEffort jp pod/be "$NS" '{.status.qosClass}'

checks_done
