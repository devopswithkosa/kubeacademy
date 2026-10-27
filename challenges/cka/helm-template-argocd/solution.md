# Solution

```bash
helm repo add argocd https://argoproj.github.io/argo-helm
helm repo update
kubectl create namespace {{NS}}

# Find the value that controls the CRDs
helm show values argocd/argo-cd --version 7.7.3 | grep -n -A3 '^crds:'

helm template argocd argocd/argo-cd --version 7.7.3 \
  --namespace {{NS}} --set crds.install=false > ~/{{OUT_FILE}}

grep -c '^kind: CustomResourceDefinition' ~/{{OUT_FILE}}   # 0
grep -A2 '^kind: Deployment' ~/{{OUT_FILE}} | grep name:
```

**Why:** `--skip-crds` only skips files in a chart's special `crds/` directory. The argo-cd chart
ships its CRDs as **ordinary templates** (`templates/crds/`) guarded by the value
`crds.install`, so `--skip-crds` leaves them in the output. Setting `crds.install=false` is the
chart's own switch. `--namespace {{NS}}` makes the templates render `namespace: {{NS}}`
instead of `default`. Always check a chart's values (`helm show values`) for options like this.

Docs: https://helm.sh/docs/chart_best_practices/custom_resource_definitions/
