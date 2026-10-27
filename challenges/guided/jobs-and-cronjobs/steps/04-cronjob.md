# A CronJob that never overlaps

Create a CronJob **`report`** in `jobs-lab`:

- schedule `*/15 * * * *`, image `busybox:1.36`, command `sh -c 'date; echo report generated'`
- `concurrencyPolicy: Forbid` — skip a run if the previous one is still going
- `successfulJobsHistoryLimit: 3`, `failedJobsHistoryLimit: 1`

```bash
kubectl -n jobs-lab create cronjob report --image=busybox:1.36 --schedule='*/15 * * * *' \
  --dry-run=client -o yaml -- sh -c 'date; echo report generated' > report.yaml
```

The default `Allow` lets runs pile up when a job is slow; `Replace` kills the running one.
`Forbid` is the safe choice for anything that must not run twice at once (backups, reports,
migrations). Consider `startingDeadlineSeconds` too, so missed runs aren't all caught up at once.

<!-- solution -->
```bash
kubectl -n jobs-lab apply -f - <<'YAML'
apiVersion: batch/v1
kind: CronJob
metadata:
  name: report
spec:
  schedule: "*/15 * * * *"
  concurrencyPolicy: Forbid
  successfulJobsHistoryLimit: 3
  failedJobsHistoryLimit: 1
  jobTemplate:
    spec:
      backoffLimit: 2
      template:
        spec:
          restartPolicy: Never
          containers:
          - name: report
            image: busybox:1.36
            command: ["sh", "-c", "date; echo report generated"]
YAML
```
