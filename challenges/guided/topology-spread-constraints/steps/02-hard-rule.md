# DoNotSchedule is a hard rule

Simulate node maintenance: cordon {{WORKER}}, then scale `web` to **6**.

```bash
kubectl cordon {{WORKER}}
kubectl -n topology-lab scale deployment web --replicas=6
kubectl -n topology-lab get pods -o wide
kubectl -n topology-lab describe pod -l app=web | grep -A3 FailedScheduling
```

{{CONTROLPLANE}} accepts one more Pod (3 vs 2 — skew 1). The next one would make it 4 vs 2, so
it stays **Pending** with *didn't match pod topology spread constraints*. The cordoned node
still counts as a domain with 2 Pods: by default (`nodeTaintsPolicy: Ignore`) taints don't
remove a node from the skew calculation.

When 5 Pods run and 1 is Pending, run `lab check`.

<!-- solution -->
```bash
kubectl cordon {{WORKER}}
kubectl -n topology-lab scale deployment web --replicas=6
```
