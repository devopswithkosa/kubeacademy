#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=rbac-lab
kubectl -n "$NS" create role configmap-reader --verb=get,list,watch --resource=configmaps \
  --dry-run=client -o yaml | kubectl apply -f -
kubectl -n "$NS" create rolebinding reporter-configmap-reader \
  --role=configmap-reader --serviceaccount="$NS:reporter" \
  --dry-run=client -o yaml | kubectl apply -f -
