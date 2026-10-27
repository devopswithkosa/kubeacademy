#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n startup-lab patch deploy slow --type=json \
  -p='[{"op":"add","path":"/spec/template/spec/containers/0/startupProbe","value":{"httpGet":{"path":"/","port":80},"periodSeconds":5,"failureThreshold":12}}]'
wait_deploy startup-lab slow 150s

# Wait until the new Pod is Ready with 0 restarts.
for _ in $(seq 1 60); do
  kubectl -n startup-lab get pods -l app=slow --no-headers \
    -o custom-columns=D:.metadata.deletionTimestamp,R:.status.containerStatuses[0].restartCount,READY:.status.containerStatuses[0].ready \
    | awk '$1=="<none>" && $2==0 && $3=="true" {ok=1} END {exit !ok}' && exit 0
  sleep 2
done
echo "the fixed Pod did not become Ready" >&2
exit 1
