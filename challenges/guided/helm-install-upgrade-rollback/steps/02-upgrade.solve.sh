#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

helm upgrade web ~/helm-lab/web -n helm-lab --set replicaCount=3 --wait --timeout 3m
wait_deploy helm-lab web 120s
