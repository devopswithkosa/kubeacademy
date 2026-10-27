# Create the quota

Create a ResourceQuota **`team-quota`** in `quota-lab` with these hard limits:

| Resource | Hard |
|---|---|
| `requests.cpu` | `1` |
| `requests.memory` | `1Gi` |
| `limits.cpu` | `2` |
| `limits.memory` | `2Gi` |
| `pods` | `5` |

```bash
kubectl -n quota-lab create quota team-quota \
  --hard=requests.cpu=1,requests.memory=1Gi,limits.cpu=2,limits.memory=2Gi,pods=5
kubectl -n quota-lab describe quota team-quota
```

Notice the existing `shop` Pods are **not** evicted — quotas only act on new objects.

<!-- solution -->
```bash
kubectl -n quota-lab create quota team-quota \
  --hard=requests.cpu=1,requests.memory=1Gi,limits.cpu=2,limits.memory=2Gi,pods=5
```
