`helm show values ~/charts/{{CHART}}` lists every value the chart understands.
---
`helm install {{RELEASE}} ~/charts/{{CHART}} -n {{NS}} --create-namespace --set replicaCount={{REPLICAS}},service.type=NodePort`
---
`helm upgrade` without `--reuse-values` (or repeating the earlier `--set`s) resets everything else
to the chart defaults. Check with `helm get values {{RELEASE}} -n {{NS}}` and `helm history {{RELEASE}} -n {{NS}}`.
