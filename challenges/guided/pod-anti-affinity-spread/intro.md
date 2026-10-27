# Why this matters

Running 3 replicas buys you nothing if all 3 land on the same node: one node failure (or one
drain) takes them all out. The scheduler *tends* to spread Pods of the same ReplicaSet, but it
weighs that against many other factors and guarantees nothing.

**Pod anti-affinity** lets you say "don't put me next to Pods like me" per topology domain —
here, per node (`topologyKey: kubernetes.io/hostname`). It comes in two strengths:

- `preferredDuringSchedulingIgnoredDuringExecution` — a soft wish, weighed in scoring
- `requiredDuringSchedulingIgnoredDuringExecution` — a hard rule; if it can't be met, the Pod stays Pending

Everything in this lab happens in the `affinity-lab` namespace. A Deployment `web` (2
replicas) is running. Its Pods tolerate the control-plane taint so that both {{CONTROLPLANE}}
and {{WORKER}} are usable — in production you'd spread across worker nodes (or zones) instead.
