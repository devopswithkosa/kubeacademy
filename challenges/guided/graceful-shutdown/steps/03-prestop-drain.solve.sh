#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n shutdown-lab patch deployment web -p '{"spec":{"template":{"spec":{"containers":[{"name":"web",
  "lifecycle":{"preStop":{"exec":{"command":["sh","-c","sleep 5"]}}}}]}}}}'
wait_deploy shutdown-lab web 120s
