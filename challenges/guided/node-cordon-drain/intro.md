# Why this matters

Nodes need maintenance: kernel patches, kubelet upgrades, hardware swaps. Shutting a node down
without preparation kills its Pods abruptly and the replacements only start after the node is
declared dead (minutes later). The safe routine is:

1. **cordon** — mark the node unschedulable so nothing new lands there
2. **drain** — *evict* its Pods gracefully, respecting **PodDisruptionBudgets**, so controllers
   recreate them elsewhere first
3. do the maintenance
4. **uncordon** — allow scheduling again

Everything in this lab happens in the `drain-lab` namespace. Two Deployments are running and
prefer the worker node **{{WORKER}}**:

- **`web`** — 4 nginx replicas (`app=web`)
- **`cache`** — 1 replica that uses an `emptyDir` volume (`app=cache`)

Both tolerate the control-plane taint so they have somewhere to go during the drain. Cleanup
always uncordons {{WORKER}}.
