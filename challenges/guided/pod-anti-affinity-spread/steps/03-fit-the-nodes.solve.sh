#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=affinity-lab
kubectl -n "$NS" scale deployment cache --replicas=2
wait_deploy "$NS" cache 120s
for _ in $(seq 1 30); do
  kubectl -n "$NS" get pods -l app=cache --no-headers | grep -q Pending || break
  sleep 2
done
