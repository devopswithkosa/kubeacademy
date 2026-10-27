# Why this matters

Nodes get drained for upgrades, kernel patches and autoscaler scale-downs. `kubectl drain` (and
the cluster autoscaler) don't delete Pods directly — they use the **Eviction API**, which
respects **PodDisruptionBudgets**. Without a PDB, a drain may evict every replica of your app at
once; with a badly written PDB, a drain can hang forever.

A PDB only guards against *voluntary* disruptions (evictions). It does not stop a node from
crashing, and it does not apply to plain `kubectl delete pod`.

Everything in this lab happens in the `pdb-lab` namespace. A Deployment `web` (3 replicas) runs
on {{WORKER}}. Nothing in this lab actually drains a node — we use server-side dry runs.
