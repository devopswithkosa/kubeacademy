# Delete the claims: Delete vs Retain

Delete the Pods first (a PVC in use is protected by the `kubernetes.io/pvc-protection`
finalizer and stays `Terminating`), then both PVCs:

```bash
kubectl -n pvc-lab delete pod writer keeper --now
kubectl -n pvc-lab delete pvc data keep
kubectl get pv -w
```

- The PV of **`data`** (policy `Delete`) disappears, and local-path removes its directory —
  the data is gone.
- The PV of **`keep`** (policy `Retain`) stays, with STATUS **`Released`**. The data is still on
  the node. A Released PV is *not* reused automatically: an admin inspects it, then deletes it
  or removes `spec.claimRef` to make it `Available` again.

Takeaways:

- `Pending` + `WaitForFirstConsumer` is normal until a Pod uses the claim
- choose `Retain` for precious data, `Delete` for scratch data
- check `allowVolumeExpansion` before promising anyone you can grow a volume

When the `data` PV is gone and the `keep` PV is Released, run `lab check`.

<!-- solution -->
```bash
kubectl -n pvc-lab delete pod writer keeper --now
kubectl -n pvc-lab delete pvc data keep
```
