# Choose a zero-downtime strategy

The default strategy is `maxSurge: 25%`, `maxUnavailable: 25%` — with 4 replicas, one Pod may
be taken away *before* its replacement is Ready. For an app that must always run at full
capacity, use **surge-only** updates:

- `maxSurge: 1` — start one extra Pod at a time
- `maxUnavailable: 0` — never drop below 4 Ready Pods

```bash
kubectl -n rollout-lab get deploy web -o jsonpath='{.spec.strategy}{"\n"}'
kubectl -n rollout-lab patch deployment web \
  -p '{"spec":{"strategy":{"rollingUpdate":{"maxSurge":1,"maxUnavailable":0}}}}'
```

Changing the strategy doesn't touch the Pod template, so no rollout happens yet. The trade-off:
surge needs spare cluster capacity for the extra Pod.

<!-- solution -->
```bash
kubectl -n rollout-lab patch deployment web \
  -p '{"spec":{"strategy":{"rollingUpdate":{"maxSurge":1,"maxUnavailable":0}}}}'
```
