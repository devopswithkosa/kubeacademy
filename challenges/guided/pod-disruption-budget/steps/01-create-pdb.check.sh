#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=pdb-lab
check    "PDB web-pdb exists"           kubectl -n "$NS" get pdb web-pdb
check_eq "Selects app=web"      web     jp pdb/web-pdb "$NS" '{.spec.selector.matchLabels.app}'
check_eq "minAvailable is 2"    2       jp pdb/web-pdb "$NS" '{.spec.minAvailable}'
check_eq "3 healthy Pods"       3       jp pdb/web-pdb "$NS" '{.status.currentHealthy}'
check_eq "1 disruption allowed" 1       jp pdb/web-pdb "$NS" '{.status.disruptionsAllowed}'

checks_done
