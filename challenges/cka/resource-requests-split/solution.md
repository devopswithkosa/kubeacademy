# Solution

1. Work out what's free on the node:

```bash
kubectl describe node {{WORKER}} | grep -A7 -E '^Allocatable|^Allocated resources'
kubectl get pods -A -o wide --field-selector spec.nodeName={{WORKER}}
```

Example (1 CPU / ~1.9Gi node): allocatable 1000m CPU, 1900Mi memory; other Pods already
request ~200m CPU and ~150Mi memory.

- CPU: (1000m − 200m) ÷ {{REPLICAS}} ≈ {{EX_CPU}}m → ~10% headroom, at most the 400m limit → **{{EX_CPU_PICK}}m**
- Memory: (1900Mi − 150Mi) ÷ {{REPLICAS}} ≈ {{EX_MEM}}Mi → ~10% headroom, at most the 640Mi limit → **{{EX_MEM_PICK}}Mi**

2. Apply the new requests without getting stuck in a rolling update:

```bash
kubectl -n {{NS}} scale deploy {{DEPLOY}} --replicas=0
kubectl -n {{NS}} set resources deploy {{DEPLOY}} -c {{DEPLOY}} --requests=cpu={{EX_CPU_PICK}}m,memory={{EX_MEM_PICK}}Mi
kubectl -n {{NS}} scale deploy {{DEPLOY}} --replicas={{REPLICAS}}
kubectl -n {{NS}} rollout status deploy {{DEPLOY}}
kubectl -n {{NS}} get pods -o wide
```

**Why:** the scheduler places Pods by their **requests**, not by actual usage. Sizing requests
to (free capacity ÷ replicas) reserves the node fairly for the {{REPLICAS}} replicas. A rolling update
first creates a surge Pod; on a node with no room left it stays Pending and the old Pods are
never replaced — scaling to 0 (or a `Recreate` strategy) avoids that. Requests above limits
are rejected by the API server.

Docs: https://kubernetes.io/docs/concepts/configuration/manage-resources-containers/
