#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ANN=storageclass.kubernetes.io/is-default-class
JP='{range .items[*]}{.metadata.name}|{.metadata.annotations.storageclass\.kubernetes\.io/is-default-class}|{.metadata.annotations.storageclass\.beta\.kubernetes\.io/is-default-class}{"\n"}{end}'

if [[ -f "$KA_STATE/defaults" ]]; then
  # Re-run: put the original defaults back before starting again.
  kubectl delete storageclass "$SC_NAME" --ignore-not-found >/dev/null
  while read -r sc; do
    [[ -n "$sc" ]] && kubectl annotate storageclass "$sc" "$ANN=true" --overwrite >/dev/null 2>&1 || true
  done < "$KA_STATE/defaults"
else
  kubectl get storageclass -o jsonpath="$JP" | awk -F'|' '$2 == "true" || $3 == "true" {print $1}' \
    > "$KA_STATE/defaults"
  kubectl delete storageclass "$SC_NAME" --ignore-not-found >/dev/null
fi

echo "Current StorageClasses:"
kubectl get storageclass
