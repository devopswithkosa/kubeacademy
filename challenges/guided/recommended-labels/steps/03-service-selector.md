# Select with recommended labels

Create a ClusterIP Service `shop-api` on port `80` that selects the backend Pods by
**recommended labels** — `app.kubernetes.io/name=backend` and `app.kubernetes.io/part-of=shop`
— instead of the ad-hoc `app=backend`:

```bash
kubectl -n labels-lab expose deployment backend --name=shop-api --port=80 \
  --selector='app.kubernetes.io/name=backend,app.kubernetes.io/part-of=shop'
kubectl -n labels-lab get endpointslices -l kubernetes.io/service-name=shop-api
```

Select on labels that describe *what the Pod is* (name, part-of) — never on `version`, or the
Service would drop Pods on every upgrade. Keep selectors small; every key is a label every
future Pod must carry.

<!-- solution -->
```bash
kubectl -n labels-lab expose deployment backend --name=shop-api --port=80 \
  --selector='app.kubernetes.io/name=backend,app.kubernetes.io/part-of=shop'
```
