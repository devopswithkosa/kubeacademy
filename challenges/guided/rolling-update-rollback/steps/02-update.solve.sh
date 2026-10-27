#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n rollout-lab set image deployment/web web=nginx:1.27-alpine
kubectl -n rollout-lab annotate deployment/web kubernetes.io/change-cause="upgrade to nginx 1.27" --overwrite
wait_deploy rollout-lab web 180s
