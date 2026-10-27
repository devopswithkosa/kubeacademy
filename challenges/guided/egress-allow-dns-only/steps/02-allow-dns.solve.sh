#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=egress-lab
dns()  { kubectl -n "$NS" exec deploy/client -- timeout 5 nslookup backend.egress-lab.svc.cluster.local >/dev/null 2>&1; }
http() { kubectl -n "$NS" exec deploy/client -- timeout 6 wget -q -O /dev/null -T 3 "http://$1" >/dev/null 2>&1; }
# wait_for <description> <bash condition>: poll until the policy is enforced
wait_for() {
  for _ in $(seq 1 30); do eval "$2" && return 0; sleep 2; done
  echo "timed out: $1" >&2; return 1
}

kubectl -n "$NS" apply -f - <<'YAML'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-dns
spec:
  podSelector: {}
  policyTypes:
  - Egress
  egress:
  - to:
    - namespaceSelector:
        matchLabels:
          kubernetes.io/metadata.name: kube-system
      podSelector:
        matchLabels:
          k8s-app: kube-dns
    ports:
    - protocol: UDP
      port: 53
    - protocol: TCP
      port: 53
YAML
wait_for "DNS allowed" 'dns'
