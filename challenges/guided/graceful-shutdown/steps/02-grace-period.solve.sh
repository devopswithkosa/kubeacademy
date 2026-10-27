#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n shutdown-lab patch deployment worker \
  -p '{"spec":{"template":{"spec":{"terminationGracePeriodSeconds":60}}}}'
wait_deploy shutdown-lab worker 150s
