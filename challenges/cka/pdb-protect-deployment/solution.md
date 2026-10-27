# Solution

```bash
kubectl -n {{NS}} get pods --show-labels
#  {{APP}}-...         app={{APP}},tier=api
#  metrics-exporter-... app=metrics-exporter,tier=api   <- tier=api alone would match this too

# minAvailable variant:
kubectl -n {{NS}} create pdb {{PDB}} --selector=app={{APP}} --min-available={{PDB_VALUE}}
# maxUnavailable variant:
kubectl -n {{NS}} create pdb {{PDB}} --selector=app={{APP}} --max-unavailable={{PDB_VALUE}}

kubectl -n {{NS}} get pdb {{PDB}}
# MIN AVAILABLE / MAX UNAVAILABLE as requested, ALLOWED DISRUPTIONS 1
```

Your variant asks for `{{PDB_FIELD}}: {{PDB_VALUE}}`:

```yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: {{PDB}}
  namespace: {{NS}}
spec:
  {{PDB_FIELD}}: {{PDB_VALUE}}
  selector:
    matchLabels:
      app: {{APP}}
```

**Why:** a PDB limits *voluntary* disruptions — evictions issued by `kubectl drain` or the
eviction API. The API server refuses an eviction that would drop the number of healthy matched
Pods below `minAvailable` (or take more than `maxUnavailable` away). The selector must match
only the Deployment's Pods: a PDB that also counts the exporter would compute its budget from
the wrong set of Pods. A PDB can set only one of the two fields.

Docs: https://kubernetes.io/docs/tasks/run-application/configure-pdb/
