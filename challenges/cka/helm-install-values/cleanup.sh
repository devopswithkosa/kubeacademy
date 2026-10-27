#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

if command -v helm >/dev/null 2>&1; then
  for rel in $(helm -n "$NS" list -a -q 2>/dev/null); do
    helm -n "$NS" uninstall "$rel" >/dev/null 2>&1 || true
  done
fi
kubectl delete namespace "$NS" --ignore-not-found --wait=false >/dev/null 2>&1
rm -rf "${HOME:?}/charts/${CHART:?}"
rmdir "$HOME/charts" 2>/dev/null
rm -f "$KA_STATE/chart.sha256"
true
