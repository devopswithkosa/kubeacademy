#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n topology-lab patch deployment web --type=strategic -p '
spec:
  replicas: 4
  template:
    spec:
      topologySpreadConstraints:
      - maxSkew: 1
        topologyKey: kubernetes.io/hostname
        whenUnsatisfiable: DoNotSchedule
        labelSelector:
          matchLabels:
            app: web
        matchLabelKeys:
        - pod-template-hash
'
wait_deploy topology-lab web 120s

# Wait for the old revision's Pods to finish terminating.
for _ in $(seq 1 30); do
  [[ "$(kubectl -n topology-lab get pods -l app=web --no-headers | wc -l)" -eq 4 ]] && exit 0
  sleep 2
done
