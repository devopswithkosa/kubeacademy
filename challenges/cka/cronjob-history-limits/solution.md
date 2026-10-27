# Solution

Generate the skeleton, then add the fields `kubectl create` has no flags for:

```bash
kubectl -n {{NS}} create cronjob {{CRONJOB}} --image=busybox:1.36 \
  --schedule="{{SCHEDULE}}" --dry-run=client -o yaml -- echo "{{MESSAGE}}" > cj.yaml
```

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: {{CRONJOB}}
  namespace: {{NS}}
spec:
  schedule: "{{SCHEDULE}}"
  concurrencyPolicy: Forbid
  successfulJobsHistoryLimit: {{SUCCESS_LIMIT}}
  failedJobsHistoryLimit: {{FAILED_LIMIT}}
  startingDeadlineSeconds: {{STARTING_DEADLINE}}
  jobTemplate:
    spec:
      backoffLimit: {{BACKOFF}}
      activeDeadlineSeconds: {{ACTIVE_DEADLINE}}
      template:
        spec:
          restartPolicy: OnFailure
          containers:
          - name: {{CRONJOB}}
            image: busybox:1.36
            command: ["echo", "{{MESSAGE}}"]
```

```bash
kubectl apply -f cj.yaml
kubectl -n {{NS}} create job {{JOB}} --from=cronjob/{{CRONJOB}}
kubectl -n {{NS}} wait --for=condition=complete job/{{JOB}}
kubectl -n {{NS}} logs job/{{JOB}}
```

**Why:** the CronJob-level fields control *when* Jobs start (`schedule`, `concurrencyPolicy`,
`startingDeadlineSeconds`) and how many finished Jobs are kept (`*JobsHistoryLimit`). The
`jobTemplate.spec` fields control each Job: `backoffLimit` caps the retries and
`activeDeadlineSeconds` kills the Job when it runs too long, whatever the retries left.
`kubectl create job --from=cronjob/...` copies the job template, which is the usual way to test
a CronJob without waiting for the schedule.

Docs: https://kubernetes.io/docs/concepts/workloads/controllers/cron-jobs/
