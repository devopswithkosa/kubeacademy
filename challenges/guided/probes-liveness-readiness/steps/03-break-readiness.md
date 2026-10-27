# Watch readiness fail safely

Change **only the readiness probe** path to `/healthz` (which nginx doesn't serve).

Kubernetes keeps the old ReplicaSet's Pods running because the new ones never become Ready —
the rollout stalls instead of taking the app down. That is readiness protecting you.

```bash
kubectl -n probes-lab get pods -w          # new pods stay 0/1
kubectl -n probes-lab get endpointslices   # only the old pods are endpoints
```

When you see a Pod that is Running but `0/1` Ready, run `lab check`.

<!-- solution -->
```bash
kubectl -n probes-lab patch deploy api --type=json \
  -p='[{"op":"replace","path":"/spec/template/spec/containers/0/readinessProbe/httpGet/path","value":"/healthz"}]'
```
