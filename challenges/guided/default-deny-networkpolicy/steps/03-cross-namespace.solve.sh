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
  name: allow-monitoring
spec:
  podSelector:
    matchLabels:
      app: backend
  policyTypes:
  - Ingress
  ingress:
  - from:
    - namespaceSelector:
        matchLabels:
          kubernetes.io/metadata.name: netpol-lab-mon
      podSelector:
        matchLabels:
          app: prober
    ports:
    - protocol: TCP
      port: 80
YAML
wait_for "prober allowed" 'reach netpol-lab-mon prober "$BACKEND"'
