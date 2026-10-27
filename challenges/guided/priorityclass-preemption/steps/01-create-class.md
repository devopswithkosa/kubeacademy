# Create a PriorityClass for critical workloads

Look at what already exists:

```bash
kubectl get priorityclass
```

`system-cluster-critical` and `system-node-critical` are reserved for cluster components (DNS,
CNI, kube-proxy). Your own classes must stay below 1,000,000,000.

Create a PriorityClass **`lab-critical`**:

- `value: 1000000`
- `globalDefault: false`
- a `description` saying what it is for

```bash
kubectl create priorityclass lab-critical --value=1000000 \
  --description="Customer-facing services that may preempt batch work"
```

<!-- solution -->
```bash
kubectl create priorityclass lab-critical --value=1000000 --global-default=false \
  --description="Customer-facing services that may preempt batch work"
```
