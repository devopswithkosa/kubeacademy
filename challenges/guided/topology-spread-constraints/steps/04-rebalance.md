# Rebalance after maintenance

Maintenance is over. Uncordon {{WORKER}}:

```bash
kubectl uncordon {{WORKER}}
kubectl -n topology-lab get pods -o wide
```

Nothing moves! Spread constraints (like affinity) are only evaluated when a Pod is
*scheduled*; running Pods are never rebalanced by the scheduler (that's what the
[descheduler](https://github.com/kubernetes-sigs/descheduler) project is for). A new rollout
does reschedule everything — so switch back to the hard rule, which also triggers one:

```bash
kubectl -n topology-lab patch deployment web --type=json \
  -p='[{"op":"replace","path":"/spec/template/spec/topologySpreadConstraints/0/whenUnsatisfiable","value":"DoNotSchedule"}]'
kubectl -n topology-lab rollout status deployment web
kubectl -n topology-lab get pods -o wide          # 3 + 3
```

Takeaways:

- **topologySpreadConstraints** express *balance*; anti-affinity expresses *exclusion*
- `DoNotSchedule` = hard, can leave Pods Pending; `ScheduleAnyway` = soft
- add `matchLabelKeys: [pod-template-hash]` so rollouts spread each revision
- nothing rebalances running Pods automatically

<!-- solution -->
```bash
kubectl uncordon {{WORKER}}
kubectl -n topology-lab patch deployment web --type=json \
  -p='[{"op":"replace","path":"/spec/template/spec/topologySpreadConstraints/0/whenUnsatisfiable","value":"DoNotSchedule"}]'
```
