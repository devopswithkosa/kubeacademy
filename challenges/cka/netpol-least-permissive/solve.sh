#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl apply -f "$HOME/netpol-options/policy-$GOOD.yaml"

# Wait until the client gets through with the policy in place.
for _ in $(seq 1 30); do
  code=$(kubectl -n "$WEB_NS" exec "deploy/$CLIENT" -- \
    curl -s -o /dev/null -w '%{http_code}' --max-time 4 "http://$API.$DATA_NS" 2>/dev/null || true)
  [[ "$code" == 200 ]] && break
  sleep 2
done
echo "$CLIENT -> $API: $code"
[[ "$code" == 200 ]]
