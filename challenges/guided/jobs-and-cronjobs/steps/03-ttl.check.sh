#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=jobs-lab
check_eq "tidy has ttlSecondsAfterFinished 300" 300 jp job/tidy "$NS" '{.spec.ttlSecondsAfterFinished}'
check_eq "tidy succeeded" 1 jp job/tidy "$NS" '{.status.succeeded}'

checks_done
