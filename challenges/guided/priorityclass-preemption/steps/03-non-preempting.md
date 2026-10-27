# A class for batch work that never preempts

Batch jobs should be scheduled *before* best-effort stuff when capacity frees up, but they
should never kick out running Pods. That's `preemptionPolicy: Never`.

Create a PriorityClass **`lab-batch`**:

- `value: 1000`
- `preemptionPolicy: Never`
- `globalDefault: false`

```bash
kubectl create priorityclass lab-batch --value=1000 --preemption-policy=Never \
  --description="Batch work: queued ahead of default Pods, never preempts"
```

Rules of thumb:

- **Never** set `globalDefault: true` casually — every new Pod without a class gets it,
  which silently changes who can evict whom. At most one class may be the global default.
- Keep the number of classes small (e.g. critical / default / batch) and give high values only
  to workloads that are allowed to evict others.
- Use a ResourceQuota with `scopeSelector` on `PriorityClass` to stop teams from simply giving
  everything `lab-critical`.
- Protect important low-priority work with a PodDisruptionBudget (preemption respects it on a
  best-effort basis only).

<!-- solution -->
```bash
kubectl create priorityclass lab-batch --value=1000 --preemption-policy=Never --global-default=false \
  --description="Batch work: queued ahead of default Pods, never preempts"
```
