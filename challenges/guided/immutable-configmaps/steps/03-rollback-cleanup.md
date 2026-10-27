# Roll back, then clean up

`debug` turns out to be too noisy. Because `app-config-v1` still exists, going back is a plain
rollout undo — the previous Pod template references the previous ConfigMap:

```bash
kubectl -n immutable-lab rollout undo deployment app
kubectl -n immutable-lab rollout status deployment app
kubectl -n immutable-lab exec deploy/app -- printenv LOG_LEVEL      # info
```

Finally delete the old **mutable** `app-config`, which nothing uses any more:

```bash
kubectl -n immutable-lab delete configmap app-config
```

Keep the last few versions around (they're what makes `rollout undo` work) and garbage-collect
older ones — Kustomize/Helm or a simple label like `app=app` plus a cleanup job can do that.

Takeaways:

- **immutable: true** — no accidental edits, less kubelet/API server load
- every change is a **new versioned name** → a normal, observable rollout
- keep old versions so **rollbacks** restore the matching config

<!-- solution -->
```bash
kubectl -n immutable-lab rollout undo deployment app
kubectl -n immutable-lab delete configmap app-config
```
