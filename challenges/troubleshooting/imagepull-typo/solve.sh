#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n "$NS" set image "deployment/$DEPLOY" "$DEPLOY=$IMAGE" >/dev/null
wait_deploy "$NS" "$DEPLOY" 180s

# Wait until only the 2 new Pods are left (the old ones never started, so they go quickly).
for _ in $(seq 1 24); do
  imgs=$(kubectl -n "$NS" get pods -l "app=$DEPLOY" -o jsonpath='{range .items[*]}{.spec.containers[0].image}{"\n"}{end}')
  if [[ $(grep -c . <<<"$imgs") == 2 && -z "$(grep -vxF "$IMAGE" <<<"$imgs")" ]]; then exit 0; fi
  sleep 5
done
echo "old $DEPLOY Pods are still around" >&2
exit 1
