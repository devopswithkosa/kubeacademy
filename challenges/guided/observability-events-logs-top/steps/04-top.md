# kubectl top: who is burning CPU?

Something in `obs-lab` is using far more CPU than everything else. Find it with live metrics:

```bash
kubectl top nodes
kubectl -n obs-lab top pods --sort-by=cpu
kubectl -n obs-lab top pods --containers          # per container
kubectl -n obs-lab get deploy -o custom-columns=NAME:.metadata.name,REQ:.spec.template.spec.containers[0].resources.requests.cpu,LIM:.spec.template.spec.containers[0].resources.limits.cpu
```

If `top` says `metrics not available yet`, wait a minute — metrics-server needs a couple of
scrapes. `top` shows a *current* sample, not history: use it to find a hot spot, then a real
monitoring stack (Prometheus) to trend it. Compare usage with requests/limits: the top
consumer is pinned at its **CPU limit**, i.e. it is being throttled.

It's a runaway job nobody needs. **Scale the Deployment that owns the hungriest Pod to 0**
(leave the others running).

Then run `lab check`.

<!-- solution -->
```bash
kubectl -n obs-lab top pods --sort-by=cpu        # reporter-... ~200m
kubectl -n obs-lab scale deployment reporter --replicas=0
```
