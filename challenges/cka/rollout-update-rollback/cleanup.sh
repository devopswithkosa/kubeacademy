#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl delete namespace "$NS" --ignore-not-found --wait=false
as_root rm -f "$HISTORY_FILE" 2>/dev/null
as_root rmdir "$(dirname "$HISTORY_FILE")" 2>/dev/null
true
