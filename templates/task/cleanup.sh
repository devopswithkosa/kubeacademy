#!/usr/bin/env bash
# Removes everything setup.sh and the candidate created.
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl delete namespace "$NS" --ignore-not-found --wait=false
