#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n quota-lab set resources deployment shop \
  --requests=cpu=100m,memory=64Mi --limits=cpu=200m,memory=128Mi
wait_deploy quota-lab shop 180s
