#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n secrets-lab create secret generic api-token --from-literal=token=t0ps3cret \
  --dry-run=client -o yaml | kubectl apply -f -
