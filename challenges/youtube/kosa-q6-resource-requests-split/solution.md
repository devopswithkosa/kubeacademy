# Solution

1. Scale down, so your own Pods don't count, then read what the node can give:

```bash
kubectl -n {{NS}} scale deploy {{DEPLOY}} --replicas=0
kubectl describe node {{WORKER}} | grep -A7 -E '^Allocatable|^Allocated resources'
```

Example (Killercoda worker, 1 CPU / ~1.8Gi): allocatable **1000m** CPU and **~1800Mi** memory.
Other Pods (CNI, kube-proxy and so on) already request about **150m** CPU and **~250Mi** memory.

2. Work out the share per replica:

```
CPU:    (1000m − 150m) ÷ 3 ≈ 283m  → round down, keep headroom   → 250m   (≤ 300m limit ✔)
Memory: (1800Mi − 250Mi) ÷ 3 ≈ 516Mi → above the 500Mi limit!     → 450Mi  (≤ 500Mi limit ✔)
```

Requests may never be higher than limits, and we may not change the limits, so memory is capped
just below 500Mi.

3. Set the requests (only the requests) and scale back up:

```bash
kubectl -n {{NS}} set resources deploy {{DEPLOY}} -c {{DEPLOY}} --requests=cpu=250m,memory=450Mi
kubectl -n {{NS}} scale deploy {{DEPLOY}} --replicas={{REPLICAS}}
kubectl -n {{NS}} rollout status deploy {{DEPLOY}}
kubectl -n {{NS}} get pods -o wide
kubectl describe node {{WORKER}} | grep -A7 'Allocated resources'
```

Use your node's real numbers. Any value that leaves room for the other Pods, stays at or below the
limits, and lets all {{REPLICAS}} replicas run is correct.

**Why:** the scheduler places Pods by their **requests**, not by real usage, so (free capacity ÷
replicas) reserves the node fairly. If you edit in place, a rolling update first adds a surge Pod;
on a full node it stays Pending and the old Pods are never replaced. Scaling to 0 avoids that.
If the Pod has **init containers**, give them the same requests too.

Docs: https://kubernetes.io/docs/concepts/configuration/manage-resources-containers/
