#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

# In case the chart was installed as well as rendered.
if command -v helm >/dev/null 2>&1; then
  for rel in $(helm -n "$NS" list -q 2>/dev/null); do
    helm -n "$NS" uninstall "$rel" >/dev/null 2>&1 || true
  done
fi
kubectl delete namespace "$NS" --ignore-not-found --wait=false >/dev/null 2>&1 || true

if [[ ! -f "$KA_STATE/crds-existed" ]]; then
  kubectl delete crd applications.argoproj.io applicationsets.argoproj.io appprojects.argoproj.io \
    --ignore-not-found >/dev/null 2>&1 || true
fi
if [[ ! -f "$KA_STATE/repo-existed" ]] && command -v helm >/dev/null 2>&1; then
  helm repo remove argocd >/dev/null 2>&1 || true
fi
rm -f "$HOME/$OUT_FILE" "$KA_STATE/crds-existed" "$KA_STATE/repo-existed"
true
