#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=drain-lab
W=$(ka_worker)
check_eq "$W is unschedulable (cordoned)" true jp "node/$W" "" '{.spec.unschedulable}'
check_eq "web is back at 4 replicas" 4 jp deploy/web "$NS" '{.spec.replicas}'

checks_done
