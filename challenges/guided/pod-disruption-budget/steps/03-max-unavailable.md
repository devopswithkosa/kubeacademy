# Prefer maxUnavailable

Switch the PDB to `maxUnavailable: 1` (a PDB has *either* `minAvailable` *or*
`maxUnavailable`, so remove the old field):

```bash
kubectl -n pdb-lab patch pdb web-pdb --type=merge \
  -p '{"spec":{"minAvailable":null,"maxUnavailable":1}}'
kubectl -n pdb-lab get pdb web-pdb
kubectl drain {{WORKER}} --pod-selector=app=web --dry-run=server --timeout=20s
```

The dry-run drain now succeeds. `maxUnavailable` is usually the better choice: it keeps
working when you scale the Deployment up or down (an HPA changing replicas won't turn
`minAvailable: 3` into "zero disruptions"), and it always lets maintenance make progress one
Pod at a time.

Optional: evict one Pod for real via the Eviction API and watch the replacement appear —
`kubectl delete` would skip the PDB, an eviction does not:

```bash
POD=$(kubectl -n pdb-lab get pod -l app=web -o jsonpath='{.items[0].metadata.name}')
kubectl create --raw /api/v1/namespaces/pdb-lab/pods/$POD/eviction -f - <<EOF2
{"apiVersion":"policy/v1","kind":"Eviction","metadata":{"name":"$POD","namespace":"pdb-lab"}}
EOF2
```

<!-- solution -->
```bash
kubectl -n pdb-lab patch pdb web-pdb --type=merge \
  -p '{"spec":{"minAvailable":null,"maxUnavailable":1}}'
```
