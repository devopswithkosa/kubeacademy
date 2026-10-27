#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n caps-lab set image deployment/web web=nginxinc/nginx-unprivileged:1.27-alpine
kubectl -n caps-lab patch deployment web --type=json -p='[
  {"op":"replace","path":"/spec/template/spec/containers/0/ports/0/containerPort","value":8080}]'
wait_deploy caps-lab web 180s
# The check execs into deploy/web: wait until the old Pods are fully gone.
for _ in $(seq 1 45); do
  [[ -z "$(kubectl -n caps-lab get pods -l app=web -o jsonpath='{.items[?(@.metadata.deletionTimestamp)].metadata.name}')" ]] && break
  sleep 2
done
