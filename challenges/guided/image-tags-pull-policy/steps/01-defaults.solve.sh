#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n images-lab run pinned --image=busybox:1.36 -- sleep 3600
kubectl -n images-lab wait --for=condition=Ready pod/pinned --timeout=120s
