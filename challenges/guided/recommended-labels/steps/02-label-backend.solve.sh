#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

L='"app.kubernetes.io/name":"backend","app.kubernetes.io/component":"api","app.kubernetes.io/part-of":"shop","app.kubernetes.io/managed-by":"kubectl"'
kubectl -n labels-lab patch deployment backend --type=merge \
  -p "{\"metadata\":{\"labels\":{$L}},\"spec\":{\"template\":{\"metadata\":{\"labels\":{$L}}}}}"
wait_deploy labels-lab backend
for _ in $(seq 1 30); do
  n=$(kubectl -n labels-lab get pods -l app.kubernetes.io/part-of=shop --field-selector=status.phase=Running --no-headers 2>/dev/null | wc -l)
  (( n >= 4 )) && break
  sleep 2
done
