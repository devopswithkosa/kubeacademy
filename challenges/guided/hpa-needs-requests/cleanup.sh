#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl delete namespace hpa-lab --ignore-not-found --wait=false
release_metrics_server
