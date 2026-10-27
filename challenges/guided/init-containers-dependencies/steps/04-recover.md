# Recover

Bring the database back:

```bash
kubectl -n init-lab scale deployment db --replicas=1
kubectl -n init-lab get pods -w
```

The app recovers on its next restart attempt — after a back-off delay that can grow up to 5
minutes (usually much less here). That delay is one more reason to keep apps *running* and
merely **not Ready** while a dependency is down.

Takeaways:

- **init containers** order startup and keep wait/migration logic out of the app image
- `Init:N/M` tells you exactly which step a Pod is stuck on — check `kubectl logs -c <init>`
- they don't re-run on container restarts: handle runtime dependency loss in the app

<!-- solution -->
```bash
kubectl -n init-lab scale deployment db --replicas=1
```
