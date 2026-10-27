#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl uncordon "$(ka_worker)"
kubectl -n topology-lab patch deployment web --type=json \
  -p='[{"op":"replace","path":"/spec/template/spec/topologySpreadConstraints/0/whenUnsatisfiable","value":"DoNotSchedule"}]'
wait_deploy topology-lab web 180s

# Wait for the old revision's Pods to finish terminating.
for _ in $(seq 1 30); do
  [[ "$(kubectl -n topology-lab get pods -l app=web --no-headers | wc -l)" -eq 6 ]] && exit 0
  sleep 2
done
