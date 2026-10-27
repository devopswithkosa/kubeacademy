`kubectl autoscale` can create most of this in one command — then add what it can't.
---
The stabilization window lives under `spec.behavior.scaleDown`. Only the `autoscaling/v2` API has `behavior`.
---
`kubectl -n {{NS}} autoscale deploy {{APP}} --name {{HPA}} --cpu-percent={{CPU_PCT}} --min={{MIN_REPLICAS}} --max={{MAX_REPLICAS}}`, then `kubectl edit hpa` to add `behavior.scaleDown.stabilizationWindowSeconds: {{WINDOW}}`.
