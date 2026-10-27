#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl delete namespace debug-lab --ignore-not-found --wait=false
# Node debugger Pods land in the current namespace if -n was forgotten.
worker=$(ka_worker)
kubectl get pods -A -o jsonpath='{range .items[*]}{.metadata.namespace}{" "}{.metadata.name}{"\n"}{end}' 2>/dev/null |
  grep -E " node-debugger-" | while read -r ns name; do
    kubectl -n "$ns" delete pod "$name" --ignore-not-found --wait=false >/dev/null 2>&1 || true
  done
exit 0
