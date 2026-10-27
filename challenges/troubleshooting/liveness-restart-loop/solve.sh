#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n "$NS" patch deploy "$DEPLOY" --type=json -p='[
  {"op":"replace","path":"/spec/template/spec/containers/0/livenessProbe/httpGet/port","value":80}]' >/dev/null
wait_deploy "$NS" "$DEPLOY" 180s

# "name restartCount" of the Pods that are not being deleted (same view as the validator).
current_pods() {
  kubectl -n "$NS" get pods -l "app=$DEPLOY" --no-headers \
    -o custom-columns='N:.metadata.name,D:.metadata.deletionTimestamp,R:.status.containerStatuses[0].restartCount' |
    awk '$2 == "<none>" { print $1, $3 }' | sort
}

# Settled = exactly the 2 new Pods, never restarted, and still so after a few probe periods.
for _ in $(seq 1 12); do
  before=$(current_pods)
  if [[ $(grep -c . <<<"$before") -eq 2 ]] && ! awk '{ if ($2 != 0) bad=1 } END { exit !bad }' <<<"$before"; then
    sleep 15
    [[ "$(current_pods)" == "$before" ]] && exit 0
  fi
  sleep 5
done
echo "$DEPLOY Pods did not settle" >&2
exit 1
