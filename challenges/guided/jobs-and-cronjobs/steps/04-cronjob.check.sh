#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=jobs-lab
check_eq "Schedule is */15 * * * *"        '*/15 * * * *' jp cronjob/report "$NS" '{.spec.schedule}'
check_eq "concurrencyPolicy is Forbid"     Forbid jp cronjob/report "$NS" '{.spec.concurrencyPolicy}'
check_eq "successfulJobsHistoryLimit is 3" 3      jp cronjob/report "$NS" '{.spec.successfulJobsHistoryLimit}'
check_eq "failedJobsHistoryLimit is 1"     1      jp cronjob/report "$NS" '{.spec.failedJobsHistoryLimit}'

checks_done
