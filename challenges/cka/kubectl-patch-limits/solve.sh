#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n "$NS" patch deployment "$DEPLOY" -p "
{\"spec\":{\"template\":{\"spec\":{\"containers\":[
  {\"name\":\"nginx\",\"resources\":{\"limits\":{\"cpu\":\"$CPU_LIMIT\",\"memory\":\"$MEM_LIMIT\"}}}
]}}}}"
kubectl -n "$NS" rollout status deployment "$DEPLOY" --timeout=180s
kubectl -n "$NS" get pods -l "app=$DEPLOY" \
  -o custom-columns=NAME:.metadata.name,CPU:.spec.containers[0].resources.limits.cpu,MEM:.spec.containers[0].resources.limits.memory
