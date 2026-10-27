# Roll back

Look at the history, then undo the last rollout:

```bash
kubectl -n rollout-lab rollout history deployment/web
kubectl -n rollout-lab rollout history deployment/web --revision=2   # inspect one revision
kubectl -n rollout-lab rollout undo deployment/web
kubectl -n rollout-lab rollout status deployment/web
```

`rollout undo` re-applies the previous revision's Pod template (here `nginx:1.27-alpine`); that
revision is renumbered as the newest one. Use `--to-revision=N` to jump further back.
`revisionHistoryLimit` (default 10) controls how many old ReplicaSets are kept for this.

Takeaways:

- `maxSurge` / `maxUnavailable` + a **readiness probe** decide whether a bad release hurts
- record a **change-cause** for every rollout
- `kubectl rollout undo` is your fastest fix; fix forward afterwards in Git

<!-- solution -->
```bash
kubectl -n rollout-lab rollout undo deployment/web
```
