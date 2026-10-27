# Create an HPA and watch it fail

Create a HorizontalPodAutoscaler for the `web` Deployment:

- name `web` (the default when you use `kubectl autoscale`)
- min **1**, max **5** replicas
- target **50%** average CPU utilization

```bash
kubectl -n hpa-lab autoscale deployment web --cpu-percent=50 --min=1 --max=5
kubectl -n hpa-lab get hpa web            # TARGETS: cpu: <unknown>/50%
kubectl -n hpa-lab describe hpa web       # look at Conditions and Events
```

After ~30 seconds `describe` shows `FailedGetResourceMetric ... missing request for cpu`. The HPA
exists, metrics-server works — but the HPA has nothing to compute a percentage against.

Then run `lab check`.

<!-- solution -->
```bash
kubectl -n hpa-lab autoscale deployment web --cpu-percent=50 --min=1 --max=5
```

Equivalent YAML (`autoscaling/v2`):

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: web
  namespace: hpa-lab
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: web
  minReplicas: 1
  maxReplicas: 5
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 50
```
