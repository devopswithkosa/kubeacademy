#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

CJ="cronjob/$CRONJOB"
JT='.spec.jobTemplate.spec'

check    "CronJob $CRONJOB exists in $NS"            kubectl -n "$NS" get "$CJ"
check_eq "Schedule is '$SCHEDULE'"                  "$SCHEDULE"          jp "$CJ" "$NS" '{.spec.schedule}'
check_eq "Container image is busybox:1.36"          busybox:1.36         jp "$CJ" "$NS" "{$JT.template.spec.containers[0].image}"
check_eq "concurrencyPolicy is Forbid"              Forbid               jp "$CJ" "$NS" '{.spec.concurrencyPolicy}'
check_eq "successfulJobsHistoryLimit is $SUCCESS_LIMIT" "$SUCCESS_LIMIT" jp "$CJ" "$NS" '{.spec.successfulJobsHistoryLimit}'
check_eq "failedJobsHistoryLimit is $FAILED_LIMIT"  "$FAILED_LIMIT"      jp "$CJ" "$NS" '{.spec.failedJobsHistoryLimit}'
check_eq "startingDeadlineSeconds is $STARTING_DEADLINE" "$STARTING_DEADLINE" jp "$CJ" "$NS" '{.spec.startingDeadlineSeconds}'
check_eq "Jobs use backoffLimit $BACKOFF"           "$BACKOFF"           jp "$CJ" "$NS" "{$JT.backoffLimit}"
check_eq "Jobs use activeDeadlineSeconds $ACTIVE_DEADLINE" "$ACTIVE_DEADLINE" jp "$CJ" "$NS" "{$JT.activeDeadlineSeconds}"
check_sh "Job $JOB was created from CronJob $CRONJOB" '
  [[ "$(jp "job/$JOB" "$NS" "{.metadata.ownerReferences[?(@.kind==\"CronJob\")].name}")" == "$CRONJOB" ||
     "$(jp "job/$JOB" "$NS" "{.metadata.annotations.cronjob\.kubernetes\.io/instantiate}")" == manual ]]
'
check_sh "Job $JOB completed and printed '$MESSAGE'" '
  command kubectl -n "$NS" wait --for=condition=Complete "job/$JOB" --timeout=60s &&
  command kubectl -n "$NS" logs "job/$JOB" --tail=20 | grep -qxF -- "$MESSAGE"
'

checks_done
