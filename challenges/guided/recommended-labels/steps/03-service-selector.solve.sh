#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n labels-lab expose deployment backend --name=shop-api --port=80 \
  --selector='app.kubernetes.io/name=backend,app.kubernetes.io/part-of=shop'
for _ in $(seq 1 30); do
  n=$(kubectl -n labels-lab get endpointslices -l kubernetes.io/service-name=shop-api \
      -o jsonpath="{.items[*].endpoints[*].addresses[0]}" 2>/dev/null | wc -w)
  (( n == 2 )) && break
  sleep 2
done
