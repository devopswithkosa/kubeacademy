#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n limits-lab run plain --image=nginx:1.27-alpine
kubectl -n limits-lab wait --for=condition=Ready pod/plain --timeout=120s
