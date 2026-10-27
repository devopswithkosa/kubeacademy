#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl delete namespace netpol-lab netpol-lab-mon --ignore-not-found --wait=false
