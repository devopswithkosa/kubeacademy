#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl delete namespace "$NS" --ignore-not-found --wait=false
rm -f "$FILE"
rmdir /opt/ka-answers 2>/dev/null
release_metrics_server
true
