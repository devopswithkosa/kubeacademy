#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

MANIFEST=/etc/kubernetes/manifests/kube-scheduler.yaml
healthz() { curl -sk --max-time 3 https://127.0.0.1:10259/healthz 2>/dev/null | grep -qx ok; }

# Fix the typo (kube-schedular -> kube-scheduler, schedular.conf -> scheduler.conf).
as_root sed -i 's/schedular/scheduler/g' "$MANIFEST"

for _ in $(seq 1 36); do healthz && break; sleep 5; done
for _ in $(seq 1 24); do
  [[ "$(kubectl -n kube-system get pods -l component=kube-scheduler \
        -o jsonpath='{.items[0].status.conditions[?(@.type=="Ready")].status}' 2>/dev/null)" == True ]] && break
  sleep 5
done
wait_deploy "$NS" "$APP" 180s
