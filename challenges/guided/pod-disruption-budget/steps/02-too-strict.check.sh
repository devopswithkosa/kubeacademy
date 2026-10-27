#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=pdb-lab
check_eq "minAvailable is 3"     3 jp pdb/web-pdb "$NS" '{.spec.minAvailable}'
check_eq "0 disruptions allowed" 0 jp pdb/web-pdb "$NS" '{.status.disruptionsAllowed}'
check_sh "Node was not left cordoned" '
  [[ "$(jp "node/$(ka_worker)" "" "{.spec.unschedulable}")" != true ]]
'

checks_done
