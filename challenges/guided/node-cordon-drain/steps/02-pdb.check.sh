#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=drain-lab
check    "PDB web-pdb exists"         kubectl -n "$NS" get pdb web-pdb
check_eq "minAvailable is 3"   3      jp pdb/web-pdb "$NS" '{.spec.minAvailable}'
check_eq "Selects app=web"     web    jp pdb/web-pdb "$NS" '{.spec.selector.matchLabels.app}'
check_eq "Allows 1 disruption" 1      jp pdb/web-pdb "$NS" '{.status.disruptionsAllowed}'

checks_done
