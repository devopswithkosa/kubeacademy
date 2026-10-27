# Protect the app with a PodDisruptionBudget

`kubectl drain` uses the **Eviction API**, which honours PodDisruptionBudgets. A PDB states how
much voluntary disruption an app tolerates — without one, a drain may evict every replica at
the same moment.

Create a PDB named **`web-pdb`** in `drain-lab`: selector `app=web`, **`minAvailable: 3`**.

```bash
kubectl -n drain-lab create poddisruptionbudget web-pdb --selector=app=web --min-available=3
kubectl -n drain-lab get pdb web-pdb          # ALLOWED DISRUPTIONS: 1
```

With 4 healthy replicas and `minAvailable: 3`, only **one** `web` Pod may be evicted at a time;
the drain waits until its replacement is Ready before evicting the next. Be careful: a PDB
that allows **0** disruptions (e.g. `minAvailable` equal to the replica count) blocks a drain
forever.

Then run `lab check`.

<!-- solution -->
```bash
kubectl -n drain-lab create poddisruptionbudget web-pdb --selector=app=web --min-available=3
```
