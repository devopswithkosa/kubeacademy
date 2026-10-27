#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl apply -f - <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata:
  name: app-config-v2
  namespace: immutable-lab
immutable: true
data:
  LOG_LEVEL: debug
YAML
kubectl -n immutable-lab patch deployment app --type=json \
  -p='[{"op":"replace","path":"/spec/template/spec/containers/0/envFrom/0/configMapRef/name","value":"app-config-v2"}]'
wait_deploy immutable-lab app 120s
