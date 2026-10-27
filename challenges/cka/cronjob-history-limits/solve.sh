#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl apply -f - <<YAML
apiVersion: batch/v1
kind: CronJob
metadata:
  name: $CRONJOB
  namespace: $NS
spec:
  schedule: "$SCHEDULE"
  concurrencyPolicy: Forbid
  successfulJobsHistoryLimit: $SUCCESS_LIMIT
  failedJobsHistoryLimit: $FAILED_LIMIT
  startingDeadlineSeconds: $STARTING_DEADLINE
  jobTemplate:
    spec:
      backoffLimit: $BACKOFF
      activeDeadlineSeconds: $ACTIVE_DEADLINE
      template:
        spec:
          restartPolicy: Never
          containers:
          - name: $CRONJOB
            image: busybox:1.36
            command: ["echo", "$MESSAGE"]
YAML

kubectl -n "$NS" create job "$JOB" --from="cronjob/$CRONJOB"
kubectl -n "$NS" wait --for=condition=Complete "job/$JOB" --timeout=120s
