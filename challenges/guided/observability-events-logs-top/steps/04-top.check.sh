#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=obs-lab
check_eq "The CPU hog (reporter) is scaled to 0" 0 jp deploy/reporter "$NS" '{.spec.replicas}'
check_sh "api, cache and web are still running" '
  for d in api cache web; do
    (( $(jp "deploy/$d" "$NS" "{.spec.replicas}") >= 1 )) || exit 1
  done
'
check    "metrics-server answers (kubectl top works)" kubectl top nodes

checks_done
