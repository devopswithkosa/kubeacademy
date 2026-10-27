#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

helm -n helm-lab rollback web 2 --wait --timeout 3m
wait_deploy helm-lab web 120s
