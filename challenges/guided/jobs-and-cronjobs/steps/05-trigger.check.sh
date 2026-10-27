#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=jobs-lab
check_eq "report-manual was created from cronjob/report" report \
  jp job/report-manual "$NS" '{.metadata.ownerReferences[?(@.kind=="CronJob")].name}'
check_eq "report-manual succeeded" 1 jp job/report-manual "$NS" '{.status.succeeded}'

checks_done
