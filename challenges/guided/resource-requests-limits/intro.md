# Why this matters

**Requests** are what the scheduler reserves for a container: a Pod only lands on a node with
that much unreserved CPU and memory. **Limits** are the ceiling the kernel enforces at runtime:
going over the CPU limit gets the container *throttled*, going over the memory limit gets it
*OOMKilled*.

From the two, Kubernetes derives a **QoS class** for every Pod — `BestEffort`, `Burstable` or
`Guaranteed`. When a node runs out of memory the kubelet evicts BestEffort Pods first and
Guaranteed Pods last. Pods with no requests at all are also invisible to the scheduler's
accounting, so a node can be packed far beyond what it can really run.

Everything in this lab happens in the `qos-lab` namespace. A Deployment `web` (2 replicas) is
already running — with no resources set at all.
