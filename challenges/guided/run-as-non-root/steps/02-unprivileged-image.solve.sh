#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=nonroot-lab
kubectl -n "$NS" patch deployment web --type=json -p='[
  {"op":"replace","path":"/spec/template/spec/securityContext","value":{"runAsNonRoot":true,"runAsUser":101,"runAsGroup":101}},
  {"op":"replace","path":"/spec/template/spec/containers/0/image","value":"nginxinc/nginx-unprivileged:1.27-alpine"},
  {"op":"replace","path":"/spec/template/spec/containers/0/ports","value":[{"containerPort":8080}]}
]'
wait_deploy "$NS" web 180s

# Wait for old Pods to be gone, so `exec deploy/web` reaches the new one.
for _ in $(seq 1 60); do
  [[ $(kubectl -n "$NS" get pods -l app=web --no-headers 2>/dev/null | wc -l) -eq 1 ]] && exit 0
  sleep 2
done
