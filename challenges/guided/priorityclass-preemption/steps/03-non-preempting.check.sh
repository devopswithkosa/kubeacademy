#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

check_eq "lab-batch has value 1000"           1000  jp priorityclass/lab-batch "" '{.value}'
check_eq "lab-batch has preemptionPolicy Never" Never jp priorityclass/lab-batch "" '{.preemptionPolicy}'
check_sh "Neither lab class is the global default" '
  [[ "$(jp priorityclass/lab-batch "" "{.globalDefault}")" != true &&
     "$(jp priorityclass/lab-critical "" "{.globalDefault}")" != true ]]
'

checks_done
