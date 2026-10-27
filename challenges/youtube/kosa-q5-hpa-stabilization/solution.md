# Solution

Generate the HPA with `kubectl autoscale` (fast), then add the behavior block:

```bash
kubectl -n {{NS}} autoscale deployment {{APP}} \
  --name {{HPA}} --cpu-percent={{CPU_PCT}} --min={{MIN_REPLICAS}} --max={{MAX_REPLICAS}} \
  --dry-run=client -o yaml > hpa.yaml
```

Edit `hpa.yaml` so it looks like this, then `kubectl apply -f hpa.yaml`:

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: {{HPA}}
  namespace: {{NS}}
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: {{APP}}
  minReplicas: {{MIN_REPLICAS}}
  maxReplicas: {{MAX_REPLICAS}}
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: {{CPU_PCT}}
  behavior:
    scaleDown:
      stabilizationWindowSeconds: {{WINDOW}}
```

**Why:** utilisation targets are a percentage of the Pod's CPU *request*, which is why the
Deployment sets `requests.cpu`. Without requests the HPA reports `<unknown>`.

Docs: https://kubernetes.io/docs/tasks/run-application/horizontal-pod-autoscale-walkthrough/
