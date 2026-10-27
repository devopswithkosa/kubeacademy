#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=pdb-lab
check_eq "unhealthyPodEvictionPolicy is AlwaysAllow" AlwaysAllow \
  jp pdb/web-pdb "$NS" '{.spec.unhealthyPodEvictionPolicy}'
check_eq "maxUnavailable is still 1" 1 jp pdb/web-pdb "$NS" '{.spec.maxUnavailable}'

checks_done
