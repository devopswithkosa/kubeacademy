#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=drain-lab
W=$(ka_worker)
kubectl drain "$W" --ignore-daemonsets --delete-emptydir-data --timeout=300s
wait_deploy "$NS" web 120s
wait_deploy "$NS" cache 120s
