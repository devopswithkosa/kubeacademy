#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl delete namespace "$NS" --ignore-not-found --wait=false
# In case the candidate created the missing class instead of using the default one.
kubectl delete storageclass "$BAD_SC" --ignore-not-found >/dev/null 2>&1 || true
