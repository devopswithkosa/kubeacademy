# Solution

```bash
helm show values ~/charts/{{CHART}} | grep -nE 'replicaCount|type:|tag:'

helm install {{RELEASE}} ~/charts/{{CHART}} -n {{NS}} --create-namespace \
  --set replicaCount={{REPLICAS}} --set service.type=NodePort

helm upgrade {{RELEASE}} ~/charts/{{CHART}} -n {{NS}} --reuse-values \
  --set image.tag={{NEW_TAG}}

helm history {{RELEASE}} -n {{NS}}          # revision 2: deployed
helm get values {{RELEASE}} -n {{NS}}       # replicaCount, service.type, image.tag
kubectl -n {{NS}} get deploy,svc,pods
```

**Why:** every `helm install`/`upgrade` stores a new revision with the values it used.
`helm upgrade` starts again from the chart's `values.yaml` plus the flags you pass *now*, so
without `--reuse-values` (or repeating the earlier `--set`s) the replica count and Service type
silently fall back to the defaults. `--create-namespace` is needed because `-n` alone expects an
existing namespace.

Docs: https://helm.sh/docs/helm/helm_upgrade/
