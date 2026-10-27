`helm template <release> <repo>/<chart> --version <v> --namespace <ns>` renders without installing. Redirect stdout to the file.
---
Try `--skip-crds` and count the CRDs in the output — this chart doesn't keep its CRDs in the `crds/` folder, so that flag isn't enough.
---
`helm show values argocd/argo-cd --version 7.7.3 | grep -A3 '^crds:'` — set `--set crds.install=false`.
