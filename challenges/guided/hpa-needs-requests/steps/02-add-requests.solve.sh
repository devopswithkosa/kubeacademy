#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=hpa-lab
kubectl -n "$NS" set resources deployment web --requests=cpu=20m --limits=cpu=100m
wait_deploy "$NS" web 120s
# Wait until metrics-server has scraped the new Pod and the HPA reports a value.
for _ in $(seq 1 60); do
  [[ -n "$(kubectl -n "$NS" get hpa web -o jsonpath='{.status.currentMetrics[0].resource.current.averageUtilization}')" ]] && exit 0
  sleep 5
done
echo "HPA never reported a CPU utilization" >&2; exit 1
