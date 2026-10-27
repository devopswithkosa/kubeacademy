#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl delete namespace obs-lab --ignore-not-found --wait=false
rm -f "$HOME/obs-web-logs.txt"
release_metrics_server
exit 0
