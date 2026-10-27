#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=config-lab
kubectl -n "$NS" patch configmap app-config -p '{"data":{"GREETING":"hola"}}'
# Wait (no restart) until the kubelet has synced the mounted file.
live_pod() {
  kubectl -n "$NS" get pods -l app=app --no-headers \
    -o custom-columns=N:.metadata.name,D:.metadata.deletionTimestamp,P:.status.phase |
    awk '$2=="<none>" && $3=="Running" {print $1; exit}'
}
for _ in $(seq 1 60); do
  [[ "$(kubectl -n "$NS" exec "$(live_pod)" -c app -- cat /etc/app/GREETING 2>/dev/null)" == hola ]] && exit 0
  sleep 5
done
echo "mounted file never updated" >&2; exit 1
