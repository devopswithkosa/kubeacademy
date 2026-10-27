#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl delete namespace pvc-lab --ignore-not-found --wait=false

# Retained PVs (and their directories on the node) are not removed automatically — that is the
# point of Retain — so clean them up here.
kubectl get pv -o jsonpath='{range .items[?(@.spec.storageClassName=="local-retain")]}{.metadata.name}{" "}{.spec.hostPath.path}{.spec.local.path}{" "}{.spec.nodeAffinity.required.nodeSelectorTerms[0].matchExpressions[0].values[0]}{"\n"}{end}' 2>/dev/null |
while read -r pv path node; do
  [[ -n "$pv" ]] || continue
  kubectl delete pv "$pv" --ignore-not-found --wait=false >/dev/null 2>&1 || true
  if [[ -n "$path" && -n "$node" && "$path" == *pvc-lab* ]]; then
    on_node "$node" "rm -rf '$path'" </dev/null >/dev/null 2>&1 || true
  fi
done
kubectl delete storageclass local-retain --ignore-not-found >/dev/null 2>&1 || true
exit 0
