#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

ANN=storageclass.kubernetes.io/is-default-class

kubectl delete storageclass "$SC_NAME" --ignore-not-found
if [[ -f "$KA_STATE/defaults" ]]; then
  while read -r sc; do
    [[ -n "$sc" ]] && kubectl annotate storageclass "$sc" "$ANN=true" --overwrite >/dev/null 2>&1
  done < "$KA_STATE/defaults"
fi
true
