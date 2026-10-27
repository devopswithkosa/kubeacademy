# logs --previous: why did it crash?

The `worker` Pod is in `CrashLoopBackOff`. Events only tell you *that* it keeps exiting
(`Back-off restarting failed container`); the **reason** is in the application's output.

```bash
kubectl -n obs-lab get pods -l app=worker          # RESTARTS keeps growing
kubectl -n obs-lab logs deploy/worker              # current attempt (may be empty or partial)
kubectl -n obs-lab logs deploy/worker --previous   # the attempt that just crashed
```

`--previous` (`-p`) shows the logs of the **last terminated** container instance — essential
for crash loops, where the current container may have only just started. Also try
`kubectl describe pod -l app=worker` and look at `Last State: Terminated, Exit Code: 1`.

Fix what the log complains about: set **`APP_MODE=batch`** on the `worker` Deployment.

Then run `lab check`.

<!-- solution -->
```bash
kubectl -n obs-lab set env deployment/worker APP_MODE=batch
kubectl -n obs-lab logs deploy/worker -f       # worker running in batch mode
```
