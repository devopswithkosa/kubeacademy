#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

L='"app.kubernetes.io/name":"frontend","app.kubernetes.io/component":"web","app.kubernetes.io/part-of":"shop","app.kubernetes.io/managed-by":"kubectl"'
kubectl -n labels-lab patch deployment frontend --type=merge \
  -p "{\"metadata\":{\"labels\":{$L}},\"spec\":{\"template\":{\"metadata\":{\"labels\":{$L}}}}}"
wait_deploy labels-lab frontend
