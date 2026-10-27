#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=nonroot-lab
kubectl -n "$NS" patch deployment web --type=json -p='[
  {"op":"add","path":"/spec/template/spec/securityContext/fsGroup","value":2000},
  {"op":"add","path":"/spec/template/spec/volumes","value":[{"name":"data","emptyDir":{}}]},
  {"op":"add","path":"/spec/template/spec/containers/0/volumeMounts","value":[{"name":"data","mountPath":"/data"}]}
]'
wait_deploy "$NS" web 180s

# Wait for old Pods to be gone, so `exec deploy/web` reaches the new one.
for _ in $(seq 1 60); do
  [[ $(kubectl -n "$NS" get pods -l app=web --no-headers 2>/dev/null | wc -l) -eq 1 ]] && exit 0
  sleep 2
done
