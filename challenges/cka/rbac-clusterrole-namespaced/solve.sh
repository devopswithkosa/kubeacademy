#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl create clusterrole "$ROLE" --verb=create --resource=deployments,statefulsets,daemonsets
kubectl -n "$NS" create serviceaccount "$SA"
kubectl -n "$NS" create rolebinding "$BINDING" --clusterrole="$ROLE" --serviceaccount="$NS:$SA"
