#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n config-lab rollout restart deployment app
wait_deploy config-lab app 120s
