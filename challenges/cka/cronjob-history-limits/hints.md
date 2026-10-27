`kubectl create cronjob <name> --image=busybox:1.36 --schedule="..." --dry-run=client -o yaml -- echo "..."` writes most of the manifest.
---
`concurrencyPolicy`, `successfulJobsHistoryLimit`, `failedJobsHistoryLimit` and `startingDeadlineSeconds` sit in the CronJob's `spec`; `backoffLimit` and `activeDeadlineSeconds` go in `spec.jobTemplate.spec`. `kubectl explain cronjob.spec` lists them.
---
`kubectl create job {{JOB}} --from=cronjob/{{CRONJOB}}` starts a run right now; check it with `kubectl logs job/{{JOB}}`.
