#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

check_eq "lab-critical has value 1000000" 1000000 jp priorityclass/lab-critical "" '{.value}'
check_sh "lab-critical is not the global default" \
  '[[ "$(jp priorityclass/lab-critical "" "{.globalDefault}")" != true ]]'

checks_done
