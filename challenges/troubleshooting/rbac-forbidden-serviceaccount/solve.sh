#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n "$NS" create role "$ROLE" --verb=get,list,watch --resource="$RESOURCE" >/dev/null
kubectl -n "$NS" create rolebinding "$BINDING" --role="$ROLE" --serviceaccount="$NS:$SA" >/dev/null

# The runner retries every 10s; wait for its first successful request.
for _ in $(seq 1 12); do
  kubectl -n "$NS" logs "deploy/$RUNNER" --tail=1 2>/dev/null | grep -q "OK: listed" && exit 0
  sleep 5
done
echo "$RUNNER still can't list $RESOURCE" >&2
exit 1
