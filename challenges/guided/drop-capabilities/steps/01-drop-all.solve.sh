#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

# Stock nginx is expected to break here, so there is no rollout to wait for.
kubectl -n caps-lab patch deployment web --type=json -p='[
  {"op":"add","path":"/spec/template/spec/containers/0/securityContext",
   "value":{"allowPrivilegeEscalation":false,"capabilities":{"drop":["ALL"]}}}]'
