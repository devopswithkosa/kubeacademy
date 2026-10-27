#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

W=$(ka_worker)
kubectl label node "$W" "$LABEL_KEY=$LABEL_VALUE" --overwrite >/dev/null
wait_deploy "$NS" "$DEPLOY" 180s

for _ in $(seq 1 24); do
  nodes=$(kubectl -n "$NS" get pods -l "app=$DEPLOY" --field-selector=status.phase=Running \
    -o jsonpath='{range .items[*]}{.spec.nodeName}{"\n"}{end}')
  [[ $(grep -c . <<<"$nodes") -ge 2 && -z "$(grep -vx "$W" <<<"$nodes")" ]] && exit 0
  sleep 5
done
echo "$DEPLOY Pods are not running on $W" >&2
exit 1
