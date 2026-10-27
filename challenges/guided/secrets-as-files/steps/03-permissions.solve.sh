#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=secrets-lab
kubectl -n "$NS" patch deployment app --type=json \
  -p='[{"op":"add","path":"/spec/template/spec/volumes/0/secret/defaultMode","value":256}]'
wait_deploy "$NS" app 180s
