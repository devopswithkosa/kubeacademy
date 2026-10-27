#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

for node in $(kubectl get nodes -o jsonpath='{.items[*].metadata.name}' 2>/dev/null); do
  kubectl label node "$node" "$LABEL_KEY-" >/dev/null 2>&1 || true
done
kubectl delete namespace "$NS" --ignore-not-found --wait=false
true
