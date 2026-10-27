#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=pdb-lab
check_eq "maxUnavailable is 1"       1  jp pdb/web-pdb "$NS" '{.spec.maxUnavailable}'
check_eq "minAvailable is not set"   "" jp pdb/web-pdb "$NS" '{.spec.minAvailable}'
check    "web Deployment is healthy"    wait_deploy "$NS" web 60s
check_eq "1 disruption allowed"      1  jp pdb/web-pdb "$NS" '{.status.disruptionsAllowed}'

checks_done
