#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n "$NS" set resources "deployment/$DEPLOY" --limits="memory=$MIN_LIMIT" >/dev/null
wait_deploy "$NS" "$DEPLOY" 180s

# Settled = only the new Pod is left (the old one may take its 30s grace period), it has
# never restarted, and it has finished a batch. Then make sure the next batch survives too.
pod_state() {
  kubectl -n "$NS" get pods -l "app=$DEPLOY" --no-headers \
    -o custom-columns='N:.metadata.name,R:.status.containerStatuses[0].restartCount'
}
for _ in $(seq 1 24); do
  st=$(pod_state)
  if [[ $(grep -c . <<<"$st") -eq 1 && "$(awk '{print $2}' <<<"$st")" == 0 ]] &&
     kubectl -n "$NS" logs "deploy/$DEPLOY" --tail=20 2>/dev/null | grep -q "batch done"; then
    sleep 12
    [[ "$(pod_state)" == "$st" ]] && exit 0
  fi
  sleep 5
done
echo "$DEPLOY did not settle" >&2
exit 1
