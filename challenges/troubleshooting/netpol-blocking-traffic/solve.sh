#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

# Smallest change: put the right label and port back into the existing rule.
kubectl -n "$BACK_NS" patch networkpolicy "$POLICY" --type=json -p="[
  {\"op\":\"replace\",\"path\":\"/spec/ingress/0/from/0/podSelector/matchLabels/app\",\"value\":\"$FRONTEND\"},
  {\"op\":\"replace\",\"path\":\"/spec/ingress/0/ports/0/port\",\"value\":80}]" >/dev/null

for _ in $(seq 1 10); do
  code=$(kubectl -n "$FRONT_NS" exec "deploy/$FRONTEND" -- curl -s -o /dev/null -w '%{http_code}' --max-time 4 "http://$BACKEND.$BACK_NS" 2>/dev/null || true)
  [[ "$code" == 200 ]] && break
  sleep 3
done
