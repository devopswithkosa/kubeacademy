# The PDB that blocks maintenance

A frequent mistake is `minAvailable` equal to the replica count (or `maxUnavailable: 0`). Make
the PDB that strict:

```bash
kubectl -n pdb-lab patch pdb web-pdb --type=merge -p '{"spec":{"minAvailable":3}}'
kubectl -n pdb-lab get pdb web-pdb                 # ALLOWED DISRUPTIONS: 0
```

Now ask the API server what a drain of {{WORKER}} would do — `--dry-run=server` runs the real
eviction checks without changing anything, and `--pod-selector` limits it to our Pods:

```bash
kubectl drain {{WORKER}} --pod-selector=app=web --dry-run=server --timeout=20s
```

Every eviction is refused with *Cannot evict pod as it would violate the pod's disruption
budget*. A real drain would retry forever — the node upgrade is stuck until a human intervenes.

When the PDB allows 0 disruptions, run `lab check`.

<!-- solution -->
```bash
kubectl -n pdb-lab patch pdb web-pdb --type=merge -p '{"spec":{"minAvailable":3}}'
```
