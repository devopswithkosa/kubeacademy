#!/usr/bin/env bash
# Reference solution (fix A): map the ConfigMap key to the file name the command reads.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n "$NS" patch deploy "$DEPLOY" --type=json -p="[
  {\"op\":\"add\",\"path\":\"/spec/template/spec/volumes/0/configMap/items\",
   \"value\":[{\"key\":\"$CM_KEY\",\"path\":\"$CONF_FILE\"}]}]" >/dev/null
wait_deploy "$NS" "$DEPLOY" 180s

# Wait for the crash-looping Pods to be gone and a fresh worker to have logged its start.
for _ in $(seq 1 36); do
  pods=$(kubectl -n "$NS" get pods -l "app=$DEPLOY" --no-headers 2>/dev/null | grep -c . || true)
  if [[ "$pods" == 2 ]] && kubectl -n "$NS" logs "deploy/$DEPLOY" 2>/dev/null | grep -q "worker started"; then
    exit 0
  fi
  sleep 5
done
echo "$DEPLOY did not settle" >&2
exit 1
