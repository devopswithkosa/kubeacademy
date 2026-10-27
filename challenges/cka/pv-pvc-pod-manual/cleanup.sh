#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl delete namespace "$NS" --ignore-not-found --timeout=90s >/dev/null 2>&1 || true
kubectl delete pv "$PV" --ignore-not-found --wait=false >/dev/null 2>&1 || true
for node in $(kubectl get nodes -o jsonpath='{.items[*].metadata.name}' 2>/dev/null); do
  on_node "$node" "rm -rf '$HOST_DIR'" >/dev/null 2>&1 || true
done
true
