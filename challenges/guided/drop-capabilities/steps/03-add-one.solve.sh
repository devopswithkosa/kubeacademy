#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n caps-lab patch deployment legacy -p '{"spec":{"template":{"spec":{"containers":[{"name":"legacy",
  "securityContext":{"allowPrivilegeEscalation":false,"capabilities":{"drop":["ALL"],"add":["NET_BIND_SERVICE"]}}}]}}}}'
wait_deploy caps-lab legacy 120s
# The check execs into deploy/legacy: wait until the old Pods are fully gone.
for _ in $(seq 1 45); do
  [[ -z "$(kubectl -n caps-lab get pods -l app=legacy -o jsonpath='{.items[?(@.metadata.deletionTimestamp)].metadata.name}')" ]] && break
  sleep 2
done
