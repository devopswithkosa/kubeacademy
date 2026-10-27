#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=secrets-lab
kubectl -n "$NS" patch deployment app --type=json -p='[
  {"op":"remove","path":"/spec/template/spec/containers/0/env"},
  {"op":"add","path":"/spec/template/spec/volumes","value":[{"name":"db","secret":{"secretName":"db-creds"}}]},
  {"op":"add","path":"/spec/template/spec/containers/0/volumeMounts","value":[{"name":"db","mountPath":"/etc/db","readOnly":true}]}]'
wait_deploy "$NS" app 180s
