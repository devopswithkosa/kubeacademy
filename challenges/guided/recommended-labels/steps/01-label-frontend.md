# Label the frontend

Add these labels to the `frontend` Deployment **and** to its Pod template (the Pods get their
labels from the template, not from the Deployment):

- `app.kubernetes.io/name=frontend`
- `app.kubernetes.io/component=web`
- `app.kubernetes.io/part-of=shop`
- `app.kubernetes.io/managed-by=kubectl`

**Don't change `spec.selector`.** A Deployment's selector is immutable — changing it means
deleting and recreating the Deployment. Adding labels to the template is fine as long as the
existing selector (`app: frontend`) still matches.

```bash
kubectl -n labels-lab edit deployment frontend
kubectl -n labels-lab get pods --show-labels
```

<!-- solution -->
```bash
L='"app.kubernetes.io/name":"frontend","app.kubernetes.io/component":"web","app.kubernetes.io/part-of":"shop","app.kubernetes.io/managed-by":"kubectl"'
kubectl -n labels-lab patch deployment frontend --type=merge \
  -p "{\"metadata\":{\"labels\":{$L}},\"spec\":{\"template\":{\"metadata\":{\"labels\":{$L}}}}}"
```
