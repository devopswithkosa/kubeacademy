# Why this matters

Deployments treat Pods as interchangeable cattle: random names, shared (or no) storage, any
order. Databases, queues and clustered apps need the opposite:

- a **stable identity** — `web-0` is always `web-0`, with a stable DNS name
- **its own storage** that follows it across restarts and reschedules
- **ordered** start-up, scaling and updates

A **StatefulSet** provides exactly that, together with a **headless Service** (per-Pod DNS) and
**volumeClaimTemplates** (one PVC per Pod, created from the cluster's default StorageClass —
here `local-path`).

Everything in this lab happens in the empty `sts-lab` namespace.
