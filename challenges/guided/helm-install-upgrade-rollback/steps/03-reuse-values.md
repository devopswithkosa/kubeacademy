# Upgrade again — without losing values

Now change the image tag to **`1.27.3-alpine`**. Careful: when you pass `--set` to
`helm upgrade`, values from the previous revision are **not** kept — you'd be back to 1
replica. Either repeat every value, or add **`--reuse-values`**:

```bash
helm upgrade web ~/helm-lab/web -n helm-lab --reuse-values --set image.tag=1.27.3-alpine
helm -n helm-lab get values web          # replicaCount: 3 AND image.tag
kubectl -n helm-lab get deploy web -o wide
```

(`--reuse-values` also ignores new defaults from an updated chart; for chart upgrades,
`-f my-values.yaml` with all your overrides is the more predictable habit.)

Then run `lab check`.

<!-- solution -->
```bash
helm upgrade web ~/helm-lab/web -n helm-lab --reuse-values --set image.tag=1.27.3-alpine
```
