#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

# In case the overlay was applied without a namespace, remove what it created in 'default'.
kubectl -n default delete deployment "prod-$APP" --ignore-not-found >/dev/null 2>&1
kubectl -n default delete service "prod-$APP" --ignore-not-found >/dev/null 2>&1
kubectl delete namespace "$NS" --ignore-not-found --wait=false >/dev/null 2>&1
rm -rf "${HOME:?}/kustomize/${APP:?}"
rmdir "$HOME/kustomize" 2>/dev/null
rm -f "$KA_STATE/base.sha256"
true
