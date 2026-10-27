#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=jobs-lab
check_eq "deadline has activeDeadlineSeconds 15" 15 jp job/deadline "$NS" '{.spec.activeDeadlineSeconds}'
check_eq "deadline was stopped by its deadline" DeadlineExceeded \
  jp job/deadline "$NS" '{.status.conditions[?(@.type=="Failed")].reason}'

checks_done
