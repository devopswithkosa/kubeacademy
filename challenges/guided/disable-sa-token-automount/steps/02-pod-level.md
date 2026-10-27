# Turn it off in a Pod spec

`metrics-agent` uses the namespace's `default` ServiceAccount, which other workloads share.
Instead of changing that SA, set the field in the Pod template — `spec.template.spec`:

```bash
kubectl -n automount-lab patch deployment metrics-agent \
  -p '{"spec":{"template":{"spec":{"automountServiceAccountToken":false}}}}'
kubectl -n automount-lab rollout status deployment metrics-agent
kubectl -n automount-lab get pod -l app=metrics-agent -o jsonpath='{.items[*].spec.volumes}{"\n"}'
```

No `kube-api-access-*` projected volume any more. Setting it in the Pod spec documents the
decision right next to the workload and doesn't depend on which SA the Pod happens to use.

<!-- solution -->
```bash
kubectl -n automount-lab patch deployment metrics-agent \
  -p '{"spec":{"template":{"spec":{"automountServiceAccountToken":false}}}}'
```
