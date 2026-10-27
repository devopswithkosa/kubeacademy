#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=debug-lab
# Non-interactive variant of: kubectl debug app -it --copy-to=app-debug ... -- sh
kubectl -n "$NS" debug app --copy-to=app-debug --image=busybox:1.36 --share-processes -- sleep 600
kubectl -n "$NS" wait --for=condition=Ready pod/app-debug --timeout=120s
