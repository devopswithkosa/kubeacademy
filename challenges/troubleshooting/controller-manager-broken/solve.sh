#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

MANIFEST=/etc/kubernetes/manifests/kube-controller-manager.yaml
healthz() { curl -sk --max-time 3 https://127.0.0.1:10257/healthz 2>/dev/null | grep -qx ok; }

# Fix the typo in the static Pod manifest.
as_root sed -i -e 's#/etc/kubernetes/controller-manager\.cfg#/etc/kubernetes/controller-manager.conf#' \
               -e 's#kube-controller-manger$#kube-controller-manager#' "$MANIFEST"

for _ in $(seq 1 36); do healthz && break; sleep 5; done
for _ in $(seq 1 24); do
  [[ "$(kubectl -n kube-system get pods -l component=kube-controller-manager \
        -o jsonpath='{.items[0].status.conditions[?(@.type=="Ready")].status}' 2>/dev/null)" == True ]] && break
  sleep 5
done
# The Deployment controller creates the ReplicaSet once it holds the leader lease.
for _ in $(seq 1 24); do
  [[ -n "$(kubectl -n "$NS" get rs -l app="$APP" -o name 2>/dev/null)" ]] && break
  sleep 5
done
wait_deploy "$NS" "$APP" 180s
