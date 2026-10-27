#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=rollout-lab
S='{.spec.strategy'
check_eq "Strategy is RollingUpdate" RollingUpdate jp deploy/web "$NS" "$S.type}"
check_eq "maxSurge is 1"             1             jp deploy/web "$NS" "$S.rollingUpdate.maxSurge}"
check_eq "maxUnavailable is 0"       0             jp deploy/web "$NS" "$S.rollingUpdate.maxUnavailable}"

checks_done
