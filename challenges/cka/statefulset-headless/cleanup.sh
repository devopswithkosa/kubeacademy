#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

# Deleting the namespace deletes the PVCs; local-path then removes the volumes.
kubectl delete namespace "$NS" --ignore-not-found --wait=false
