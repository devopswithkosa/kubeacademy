#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

# PVCs are namespaced; local-path PVs (reclaimPolicy Delete) are removed with them.
kubectl delete namespace sts-lab --ignore-not-found --wait=false
