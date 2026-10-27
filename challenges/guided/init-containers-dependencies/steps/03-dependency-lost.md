# Init containers only gate startup

What if the database goes away *later*? Scale it to zero:

```bash
kubectl -n init-lab scale deployment db --replicas=0
kubectl -n init-lab get pods -w
kubectl -n init-lab get pod -l app=app \
  -o jsonpath='{.status.initContainerStatuses[0].state}{"\n"}'
```

The app container exits and is restarted — but the init container is **not** run again: it
only re-runs when the whole Pod is recreated. An init container is a startup gate, not a
health check. Your app must still cope with losing a dependency at runtime (retry with
back-off, and report it through a **readiness** probe instead of exiting).

When the app container has restarted at least once, run `lab check`.

<!-- solution -->
```bash
kubectl -n init-lab scale deployment db --replicas=0
```
