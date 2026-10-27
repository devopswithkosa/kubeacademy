#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl delete namespace "$NS" --ignore-not-found --wait=false
rm -f "$FILE" "$KA_STATE/expected"
rmdir /opt/ka-answers 2>/dev/null
true
