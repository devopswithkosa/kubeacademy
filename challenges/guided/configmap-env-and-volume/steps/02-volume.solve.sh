#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=config-lab
kubectl -n "$NS" patch deployment app -p '{"spec":{"template":{"spec":{
  "volumes":[{"name":"config","configMap":{"name":"app-config"}}],
  "containers":[{"name":"app","volumeMounts":[{"name":"config","mountPath":"/etc/app"}]}]}}}}'
wait_deploy "$NS" app 120s
