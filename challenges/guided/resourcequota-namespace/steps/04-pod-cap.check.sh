#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=quota-lab
check_eq "shop wants 6 replicas"    6 jp deploy/shop "$NS" '{.spec.replicas}'
check_eq "Only 5 Pods are ready"    5 jp deploy/shop "$NS" '{.status.readyReplicas}'
check_eq "Quota reports 5 Pods used" 5 jp resourcequota/team-quota "$NS" '{.status.used.pods}'

checks_done
