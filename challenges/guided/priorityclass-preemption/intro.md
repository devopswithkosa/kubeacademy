# Why this matters

When a cluster is full, which Pods get to run? Without priorities the answer is "whoever came
first" — a batch job can keep your payment service Pending. A **PriorityClass** gives Pods a
number; when a high-priority Pod can't be scheduled, the scheduler **preempts** (evicts)
lower-priority Pods to make room.

That power is also a footgun: a class with `globalDefault: true`, or a high value handed out
freely, lets ordinary workloads evict each other.

To make "the cluster is full" reproducible, setup advertised a fake extended resource
`kubeacademy.io/slot: 2` on the worker node. In namespace `priority-lab`:

- Deployment `batch` (2 replicas) uses both slots
- Deployment `payments` (1 replica) needs one slot and is stuck **Pending**

```bash
kubectl -n priority-lab get pods -o wide
kubectl get node {{WORKER}} -o jsonpath='{.status.allocatable.kubeacademy\.io/slot}{"\n"}'
```
