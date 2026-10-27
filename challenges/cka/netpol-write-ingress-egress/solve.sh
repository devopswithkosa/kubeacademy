#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl apply -f - <<YAML
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: $POLICY
  namespace: $NS
spec:
  podSelector:
    matchLabels:
      app: $APP
  policyTypes:
  - Ingress
  - Egress
  ingress:
  - from:
    - namespaceSelector:
        matchLabels:
          kubernetes.io/metadata.name: $CLIENT_NS
      podSelector:
        matchLabels:
          role: $ROLE
    ports:
    - protocol: TCP
      port: $PORT
  egress:
  - ports:
    - protocol: UDP
      port: 53
    - protocol: TCP
      port: 53
  - to:
    - namespaceSelector:
        matchLabels:
          kubernetes.io/metadata.name: $DB_NS
    ports:
    - protocol: TCP
      port: $DB_PORT
YAML
# Give the CNI a moment to program the policy.
sleep 10
