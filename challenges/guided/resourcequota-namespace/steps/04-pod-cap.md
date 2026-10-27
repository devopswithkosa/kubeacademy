# Hit the Pod count limit

Scale `shop` to **6** replicas. The quota allows only 5 Pods in the namespace:

```bash
kubectl -n quota-lab scale deployment shop --replicas=6
kubectl -n quota-lab get deploy shop                 # READY 5/6
kubectl -n quota-lab describe quota team-quota       # pods 5/5
kubectl -n quota-lab get events --field-selector reason=FailedCreate | tail -3
```

The 6th Pod is refused with *"exceeded quota: team-quota … requested: pods=1, used: pods=5"*.
Nothing else in the cluster is affected — the blast radius is limited to this namespace, which
is exactly what a quota is for.

Takeaways: give every team namespace a quota, size it from real usage, and pair it with a
LimitRange so Pods without resources still get admitted.

<!-- solution -->
```bash
kubectl -n quota-lab scale deployment shop --replicas=6
```
