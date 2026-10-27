#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl delete namespace kustomize-lab --ignore-not-found --wait=false
rm -rf "$HOME/kustomize-lab"
exit 0
