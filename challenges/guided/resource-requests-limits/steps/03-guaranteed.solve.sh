#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n qos-lab set resources deployment web \
  --requests=cpu=100m,memory=64Mi --limits=cpu=100m,memory=64Mi
wait_deploy qos-lab web
