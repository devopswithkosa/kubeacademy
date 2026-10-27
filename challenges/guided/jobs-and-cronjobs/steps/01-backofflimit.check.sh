#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=jobs-lab
check_eq "flaky has backoffLimit 2"  2 jp job/flaky "$NS" '{.spec.backoffLimit}'
check_eq "flaky has failed for good" True \
  jp job/flaky "$NS" '{.status.conditions[?(@.type=="Failed")].status}'
check_eq "Failure reason is BackoffLimitExceeded" BackoffLimitExceeded \
  jp job/flaky "$NS" '{.status.conditions[?(@.type=="Failed")].reason}'

checks_done
