#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl delete namespace "$NS" --ignore-not-found --wait=false
# In case the candidate went cluster-wide with the same names.
kubectl delete clusterrolebinding "$BINDING" --ignore-not-found >/dev/null 2>&1 || true
kubectl delete clusterrole "$ROLE" --ignore-not-found >/dev/null 2>&1 || true
