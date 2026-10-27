# Size replicas to the topology

Scale `cache` to **2** replicas — one per node — and the Pending Pod goes away (a ReplicaSet
removes unscheduled Pods first when scaling down):

```bash
kubectl -n affinity-lab scale deployment cache --replicas=2
kubectl -n affinity-lab get pods -l app=cache -o wide
```

One more trap with *required* anti-affinity: a rolling update with the default `maxSurge`
needs an extra Pod, but every node already runs one — the surge Pod stays Pending and the
rollout stalls. Use `maxSurge: 0` / `maxUnavailable: 1` for such Deployments.

Takeaways:

- **preferred** anti-affinity: spread when possible, never block scheduling (most apps)
- **required** anti-affinity: hard guarantee, but replicas ≤ nodes and careful rollouts
- for even spreading across many nodes or zones, look at **topologySpreadConstraints**

<!-- solution -->
```bash
kubectl -n affinity-lab scale deployment cache --replicas=2
```
