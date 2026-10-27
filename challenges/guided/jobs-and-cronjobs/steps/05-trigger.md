# Test the CronJob now instead of waiting

Never wait 15 minutes to find out a CronJob is broken. Create a one-off Job from its template:

```bash
kubectl -n jobs-lab create job report-manual --from=cronjob/report
kubectl -n jobs-lab logs job/report-manual
```

The Job is an exact copy of the CronJob's `jobTemplate` (and is owned by the CronJob), so it
tests precisely what the schedule would run.

Takeaways: always set `backoffLimit`, `activeDeadlineSeconds` for anything that could hang,
`ttlSecondsAfterFinished` on plain Jobs, and `concurrencyPolicy` + history limits on CronJobs.

<!-- solution -->
```bash
kubectl -n jobs-lab create job report-manual --from=cronjob/report
kubectl -n jobs-lab wait --for=condition=complete job/report-manual --timeout=60s
```
