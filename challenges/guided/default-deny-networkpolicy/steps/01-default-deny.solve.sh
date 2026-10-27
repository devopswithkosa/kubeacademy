#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=netpol-lab
BACKEND=http://backend.netpol-lab.svc.cluster.local
reach() {
  [[ "$(kubectl -n "$1" exec "$2" -- curl -s -o /dev/null -m 3 -w "%{http_code}" "$3" 2>/dev/null)" == 200 ]]
}
# wait_for <description> <bash condition>: poll until the policy is enforced
wait_for() {
  for _ in $(seq 1 30); do eval "$2" && return 0; sleep 2; done
  echo "timed out: $1" >&2; return 1
}

kubectl -n "$NS" apply -f - <<'YAML'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny-ingress
spec:
  podSelector: {}
  policyTypes:
  - Ingress
YAML
wait_for "frontend blocked" '! reach "$NS" deploy/frontend "$BACKEND"'
wait_for "intruder blocked" '! reach "$NS" intruder "$BACKEND"'
