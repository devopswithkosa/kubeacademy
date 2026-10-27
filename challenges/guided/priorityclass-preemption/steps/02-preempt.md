# Give payments the priority and watch preemption

Set `priorityClassName: lab-critical` in the Pod template of the `payments` Deployment:

```bash
kubectl -n priority-lab patch deployment payments \
  -p '{"spec":{"template":{"spec":{"priorityClassName":"lab-critical"}}}}'
kubectl -n priority-lab get pods -w
```

The new `payments` Pod has priority 1000000, the `batch` Pods have 0. The scheduler finds no free
slot, so it **evicts one batch Pod** (gracefully, honouring its termination grace period) and
nominates the node for payments. The batch ReplicaSet creates a replacement — which now stays
Pending, because priority 0 can't preempt anything.

```bash
kubectl -n priority-lab get events --field-selector reason=Preempted
kubectl -n priority-lab get pods -o custom-columns=NAME:.metadata.name,PRIO:.spec.priority,STATUS:.status.phase
```

<!-- solution -->
```bash
kubectl -n priority-lab patch deployment payments \
  -p '{"spec":{"template":{"spec":{"priorityClassName":"lab-critical"}}}}'
kubectl -n priority-lab rollout status deployment payments
```
