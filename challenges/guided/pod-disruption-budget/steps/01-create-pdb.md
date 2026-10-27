# Create a PodDisruptionBudget

Create a PDB `web-pdb` that keeps **at least 2** `app=web` Pods available:

```bash
kubectl -n pdb-lab create poddisruptionbudget web-pdb --selector=app=web --min-available=2
kubectl -n pdb-lab get pdb web-pdb
```

`ALLOWED DISRUPTIONS` is `1`: 3 healthy Pods minus the 2 that must stay. The disruption
controller keeps this number up to date; evictions that would push it below zero are refused.

<!-- solution -->
```bash
kubectl -n pdb-lab create poddisruptionbudget web-pdb --selector=app=web --min-available=2
```
