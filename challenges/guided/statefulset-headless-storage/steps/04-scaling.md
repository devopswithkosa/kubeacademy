# Ordered scaling — and PVCs that stay

Scale up to **3**, then down to **1**:

```bash
kubectl -n sts-lab scale statefulset web --replicas=3
kubectl -n sts-lab get pods -w            # web-2 is added after web-0/web-1
kubectl -n sts-lab scale statefulset web --replicas=1
kubectl -n sts-lab get pods -w            # web-2 goes first, then web-1 (reverse order)
kubectl -n sts-lab get pvc                # www-web-1 and www-web-2 are still there!
```

Scaling down **does not delete PVCs** — by default (`persistentVolumeClaimRetentionPolicy:
whenScaled: Retain`) Kubernetes refuses to throw away data just because you scaled. Scale back
up and `web-1` gets its old volume back. Delete unused PVCs yourself when you are sure, or set
`whenScaled: Delete` / `whenDeleted: Delete` for disposable data.

When `web` is at 1 replica, run `lab check`.

<!-- solution -->
```bash
kubectl -n sts-lab scale statefulset web --replicas=3
kubectl -n sts-lab rollout status statefulset web
kubectl -n sts-lab scale statefulset web --replicas=1
```
