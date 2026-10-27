#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=obs-lab
kubectl -n "$NS" set image deployment/frontend frontend=nginx:1.27-alpine
wait_deploy "$NS" frontend 120s
