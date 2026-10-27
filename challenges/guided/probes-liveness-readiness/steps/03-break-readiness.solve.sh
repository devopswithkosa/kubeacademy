#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n probes-lab patch deploy api --type=json \
  -p='[{"op":"replace","path":"/spec/template/spec/containers/0/readinessProbe/httpGet/path","value":"/healthz"}]'

# Wait for a new Pod that is Running but never becomes Ready.
for _ in $(seq 1 60); do
  kubectl -n probes-lab get pods -l app=api --no-headers 2>/dev/null | grep -Eq '0/1 +Running' && exit 0
  sleep 2
done
echo "no Running-but-not-Ready Pod appeared" >&2
exit 1
