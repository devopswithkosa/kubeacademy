#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n __ID__ create deployment web --image=nginx:1.27-alpine --dry-run=client -o yaml | kubectl apply -f -
wait_deploy __ID__ web
