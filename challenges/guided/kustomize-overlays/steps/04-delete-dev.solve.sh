#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl delete -k ~/kustomize-lab/overlays/dev --wait=true
