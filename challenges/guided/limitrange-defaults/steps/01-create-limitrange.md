# Create a LimitRange

Create a LimitRange **`container-defaults`** in `limits-lab` for `type: Container`:

| Field | cpu | memory |
|---|---|---|
| `defaultRequest` | `100m` | `64Mi` |
| `default` (= default *limit*) | `200m` | `128Mi` |
| `max` | `500m` | `256Mi` |

There is no imperative `kubectl create` for LimitRange — write the YAML:

```bash
kubectl -n limits-lab apply -f limitrange.yaml
kubectl -n limits-lab describe limitrange container-defaults
```

<!-- solution -->
```bash
kubectl -n limits-lab apply -f - <<'YAML'
apiVersion: v1
kind: LimitRange
metadata:
  name: container-defaults
spec:
  limits:
  - type: Container
    defaultRequest:
      cpu: 100m
      memory: 64Mi
    default:
      cpu: 200m
      memory: 128Mi
    max:
      cpu: 500m
      memory: 256Mi
YAML
```
