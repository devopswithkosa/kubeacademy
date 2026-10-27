#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n "$NS" patch deploy "$APP" --type=json -p="[
  {\"op\":\"add\",\"path\":\"/spec/template/spec/containers/-\",\"value\":{
    \"name\":\"$SIDECAR\",\"image\":\"busybox:stable\",
    \"command\":[\"/bin/sh\",\"-c\",\"tail -F $LOGFILE\"],
    \"volumeMounts\":[{\"name\":\"logs\",\"mountPath\":\"/var/log\"}]}}]"

kubectl -n "$NS" rollout status deploy "$APP" --timeout=180s

# Wait for the first log lines to come through the sidecar.
for _ in $(seq 1 30); do
  if kubectl -n "$NS" logs "deploy/$APP" -c "$SIDECAR" --tail=20 2>/dev/null | grep -q "$APP GET"; then
    kubectl -n "$NS" logs "deploy/$APP" -c "$SIDECAR" --tail=3
    exit 0
  fi
  sleep 3
done
echo "no log lines from $SIDECAR yet"; exit 1
