#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=config-lab
kubectl -n "$NS" patch deployment app --type=strategic -p '{"spec":{"template":{"spec":{"containers":[{"name":"app","envFrom":[{"configMapRef":{"name":"app-config"}}]}]}}}}'
wait_deploy "$NS" app 120s
