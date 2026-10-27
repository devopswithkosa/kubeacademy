# Watch liveness kill a healthy app

The app needs 30 seconds to boot, but the liveness probe (`periodSeconds: 5`,
`failureThreshold: 3`) declares it dead after about 15 seconds. Watch what happens:

```bash
kubectl -n startup-lab get pods -w          # RESTARTS keeps climbing (Ctrl-C to stop)
kubectl -n startup-lab describe pod -l app=slow | grep -E 'Liveness|Killing'
```

You'll see `Liveness probe failed ... connection refused` followed by
`Container app failed liveness probe, will be restarted`. The app never gets the chance to
finish booting, and it ends up in `CrashLoopBackOff`.

When the Pod has restarted at least once, run `lab check`.

<!-- solution -->
Nothing to change — just wait ~20 seconds after `lab start`:

```bash
kubectl -n startup-lab get pods -l app=slow
```
