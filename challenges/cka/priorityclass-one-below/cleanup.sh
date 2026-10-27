#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl delete namespace "$NS" --ignore-not-found --wait=false
kubectl delete priorityclass "$PC" batch-low "$TOP_PC" --ignore-not-found
true
