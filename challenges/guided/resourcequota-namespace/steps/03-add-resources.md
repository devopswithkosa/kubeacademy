# Fix it: declare requests and limits

Give the `nginx` container of `shop` explicit resources:

- requests: `cpu: 100m`, `memory: 64Mi`
- limits: `cpu: 200m`, `memory: 128Mi`

```bash
kubectl -n quota-lab set resources deployment shop \
  --requests=cpu=100m,memory=64Mi --limits=cpu=200m,memory=128Mi
kubectl -n quota-lab rollout status deployment shop
kubectl -n quota-lab describe quota team-quota      # "Used" now counts the shop Pods
```

Requests are also what the scheduler uses to place Pods, so declaring them is good practice
even without a quota. (A **LimitRange** can inject defaults for teams that forget — see the
`limitrange-defaults` lab.)

<!-- solution -->
```bash
kubectl -n quota-lab set resources deployment shop \
  --requests=cpu=100m,memory=64Mi --limits=cpu=200m,memory=128Mi
```
