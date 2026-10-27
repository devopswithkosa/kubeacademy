# Uncordon and rebalance

Maintenance done — make the node schedulable again:

```bash
kubectl uncordon {{WORKER}}
kubectl -n drain-lab get pods -o wide          # still all on the other node!
```

Uncordoning does **not** move Pods back: the scheduler only places *new* Pods. To rebalance,
trigger a rolling restart (the PDB keeps it safe):

```bash
kubectl -n drain-lab rollout restart deployment web
kubectl -n drain-lab get pods -o wide -w       # new Pods prefer {{WORKER}} again
```

Takeaways:

- `cordon` = no new Pods; `drain` = cordon + graceful eviction; `uncordon` = schedulable again
- give every replicated app a PDB so drains and upgrades never take it down
- after maintenance, rebalance with `rollout restart` (or a descheduler)

When `web` has Pods on {{WORKER}} again, run `lab check`.

<!-- solution -->
```bash
kubectl uncordon {{WORKER}}
kubectl -n drain-lab rollout restart deployment web
```
