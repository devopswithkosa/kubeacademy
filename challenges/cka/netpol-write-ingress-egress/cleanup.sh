#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl delete namespace "$NS" "$CLIENT_NS" "$DB_NS" --ignore-not-found --wait=false
kubectl delete namespace -l ka-probe=netpol-write --ignore-not-found --wait=false >/dev/null 2>&1
true
