# Burstable: set requests

Give the `web` containers **requests** of `cpu: 100m` and `memory: 64Mi` (no limits yet):

```bash
kubectl -n qos-lab set resources deployment web --requests=cpu=100m,memory=64Mi
kubectl -n qos-lab rollout status deployment web
kubectl -n qos-lab get pods -l app=web \
  -o custom-columns=NAME:.metadata.name,QOS:.status.qosClass
```

The new Pods are **Burstable**: they have a guaranteed share (the request) and may use more if
the node has spare capacity. Requests are what `kubectl describe node` adds up under
*Allocated resources* — this is how the scheduler avoids overpacking a node.

Every production container should at least set requests. Measure real usage (for example with
`kubectl top`) and set requests close to the typical value.

<!-- solution -->
```bash
kubectl -n qos-lab set resources deployment web --requests=cpu=100m,memory=64Mi
```
