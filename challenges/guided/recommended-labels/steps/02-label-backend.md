# Label the backend and query by label

Do the same for `backend`, Deployment **and** Pod template:

- `app.kubernetes.io/name=backend`
- `app.kubernetes.io/component=api`
- `app.kubernetes.io/part-of=shop`
- `app.kubernetes.io/managed-by=kubectl`

Then try a few selectors — this is the payoff of consistent labels:

```bash
kubectl -n labels-lab get pods -l app.kubernetes.io/part-of=shop                # whole system
kubectl -n labels-lab get pods -l 'app.kubernetes.io/component in (web,api)'    # set-based
kubectl -n labels-lab get pods -l 'app.kubernetes.io/component!=web'
kubectl -n labels-lab get deploy -L app.kubernetes.io/component,app.kubernetes.io/part-of
```

<!-- solution -->
```bash
L='"app.kubernetes.io/name":"backend","app.kubernetes.io/component":"api","app.kubernetes.io/part-of":"shop","app.kubernetes.io/managed-by":"kubectl"'
kubectl -n labels-lab patch deployment backend --type=merge \
  -p "{\"metadata\":{\"labels\":{$L}},\"spec\":{\"template\":{\"metadata\":{\"labels\":{$L}}}}}"
```
