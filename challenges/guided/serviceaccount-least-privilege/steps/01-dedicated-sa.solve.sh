#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=rbac-lab
kubectl delete clusterrolebinding rbac-lab-reporter-admin --ignore-not-found
kubectl -n "$NS" create serviceaccount reporter --dry-run=client -o yaml | kubectl apply -f -
kubectl -n "$NS" set serviceaccount deployment reporter reporter
wait_deploy "$NS" reporter 180s

# Wait for the old Pod (default SA) to be gone, so `exec deploy/reporter` hits the new one.
for _ in $(seq 1 60); do
  sas=$(kubectl -n "$NS" get pods -l app=reporter -o jsonpath='{.items[*].spec.serviceAccountName}')
  [[ "$sas" == reporter ]] && exit 0
  sleep 2
done
echo "old reporter Pod still around" >&2
exit 1
