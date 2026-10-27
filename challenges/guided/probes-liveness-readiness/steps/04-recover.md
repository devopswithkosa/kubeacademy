# Recover with a rollback

Instead of editing again, roll back to the previous revision:

```bash
kubectl -n probes-lab rollout undo deployment api
kubectl -n probes-lab rollout status deployment api
```

Takeaways:

- **readiness** = "send me traffic?" — fail fast, it's cheap
- **liveness** = "restart me?" — be slow and forgiving
- add a **startupProbe** for apps that boot slowly, instead of a huge `initialDelaySeconds`

<!-- solution -->
```bash
kubectl -n probes-lab rollout undo deployment api
```
