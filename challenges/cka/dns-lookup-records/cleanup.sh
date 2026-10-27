#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl delete namespace "$NS" --ignore-not-found --wait=false
[[ -n "$OUT_DIR" && "$OUT_DIR" == */dns-records ]] && as_root rm -rf "$OUT_DIR"
true
