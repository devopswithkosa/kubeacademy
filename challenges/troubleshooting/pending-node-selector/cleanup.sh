#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl delete namespace "$NS" --ignore-not-found --wait=false
# Remove the label from every node the candidate may have labelled.
kubectl label nodes --all "$LABEL_KEY-" >/dev/null 2>&1 || true
