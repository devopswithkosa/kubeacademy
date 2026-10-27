#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=drain-lab
W=$(ka_worker)
kubectl uncordon "$W"
kubectl -n "$NS" rollout restart deployment web
wait_deploy "$NS" web 180s
for _ in $(seq 1 30); do
  [[ -n "$(kubectl -n "$NS" get pods -l app=web --field-selector "spec.nodeName=$W" -o name)" ]] && break
  sleep 2
done
