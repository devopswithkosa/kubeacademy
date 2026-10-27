#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

if command -v helm >/dev/null 2>&1; then
  helm -n helm-lab uninstall web >/dev/null 2>&1 || true
fi
kubectl delete namespace helm-lab --ignore-not-found --wait=false
rm -rf "$HOME/helm-lab"
exit 0
