#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n immutable-lab rollout undo deployment app
wait_deploy immutable-lab app 120s
kubectl -n immutable-lab delete configmap app-config
