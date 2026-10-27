#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n probes-lab patch deploy api --type=strategic -p '
spec:
  template:
    spec:
      containers:
      - name: api
        readinessProbe:
          httpGet:
            path: /
            port: 80
          periodSeconds: 5
'
wait_deploy probes-lab api 120s
