# Don't let broken Pods block drains

By default a PDB also protects Pods that are Running but **not Ready**: if your app is
crash-looping, the PDB has no allowed disruptions and drains hang — protecting Pods that serve
nothing. Since Kubernetes 1.31 you can opt out of that:

```bash
kubectl -n pdb-lab patch pdb web-pdb --type=merge \
  -p '{"spec":{"unhealthyPodEvictionPolicy":"AlwaysAllow"}}'
kubectl -n pdb-lab get pdb web-pdb -o yaml | grep -A3 '^spec:'
```

With `AlwaysAllow`, Pods that aren't Ready can always be evicted; only healthy Pods count
against the budget.

Takeaways:

- give every replicated, user-facing workload a **PDB**
- prefer **maxUnavailable: 1** over `minAvailable: <replicas>`
- set **unhealthyPodEvictionPolicy: AlwaysAllow** so broken Pods don't block maintenance
- test with `kubectl drain --dry-run=server`

<!-- solution -->
```bash
kubectl -n pdb-lab patch pdb web-pdb --type=merge \
  -p '{"spec":{"unhealthyPodEvictionPolicy":"AlwaysAllow"}}'
```
