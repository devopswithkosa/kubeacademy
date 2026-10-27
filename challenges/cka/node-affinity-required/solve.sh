#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

WORKER=$(ka_worker)
kubectl label node "$WORKER" "$LABEL_KEY=$LABEL_VAL" --overwrite

kubectl -n "$NS" patch deployment "$APP" --type=merge -p "$(cat <<JSON
{"spec":{"template":{"spec":{"affinity":{"nodeAffinity":{"requiredDuringSchedulingIgnoredDuringExecution":
  {"nodeSelectorTerms":[{"matchExpressions":[{"key":"$LABEL_KEY","operator":"In","values":["$LABEL_VAL"]}]}]}}}}}}}
JSON
)"
wait_deploy "$NS" "$APP" 180s
# Let the old Pods finish terminating.
for _ in $(seq 1 30); do
  [[ "$(kubectl -n "$NS" get pods -l "app=$APP" --no-headers 2>/dev/null | wc -l)" -eq "$REPLICAS" ]] && break
  sleep 2
done
