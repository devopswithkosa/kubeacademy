`kubectl -n {{NS}} get pods --show-labels` — which label is unique to `{{APP}}`?
---
`kubectl create pdb <name> --selector=<label> --min-available=N` (or `--max-unavailable=N`) creates the whole object.
---
`kubectl -n {{NS}} get pdb {{PDB}}` should show ALLOWED DISRUPTIONS 1. If it shows a bigger expected Pod count in `kubectl describe pdb`, your selector also matches the exporter.
