#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$WEB_NS"
ensure_ns "$DATA_NS"

kubectl apply -f - >/dev/null <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $API
  namespace: $DATA_NS
spec:
  replicas: 1
  selector:
    matchLabels: {app: $API}
  template:
    metadata:
      labels: {app: $API}
    spec:
      containers:
      - name: nginx
        image: nginx:1.27-alpine
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: $API
  namespace: $DATA_NS
spec:
  selector: {app: $API}
  ports:
  - port: 80
    targetPort: 80
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $CLIENT
  namespace: $WEB_NS
spec:
  replicas: 1
  selector:
    matchLabels: {app: $CLIENT}
  template:
    metadata:
      labels: {app: $CLIENT}
    spec:
      containers:
      - name: curl
        image: curlimages/curl:8.10.1
        command: ["sh", "-c", "while true; do sleep 3600; done"]
YAML

# Re-run: no policies deployed yet.
kubectl -n "$DATA_NS" delete networkpolicy --all >/dev/null

DIR="$HOME/netpol-options"
rm -rf "$DIR"
mkdir -p "$DIR"

# Too open: every source, every port.
cat > "$DIR/policy-$OPEN.yaml" <<YAML
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: data-access-$OPEN
  namespace: $DATA_NS
spec:
  podSelector: {}
  policyTypes:
  - Ingress
  ingress:
  - {}
YAML

# Too open: any Pod in the client namespace OR anything in 172.16.0.0/16.
cat > "$DIR/policy-$WIDE.yaml" <<YAML
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: data-access-$WIDE
  namespace: $DATA_NS
spec:
  podSelector:
    matchLabels:
      app: $API
  policyTypes:
  - Ingress
  ingress:
  - from:
    - namespaceSelector:
        matchLabels:
          kubernetes.io/metadata.name: $WEB_NS
    - ipBlock:
        cidr: 172.16.0.0/16
    ports:
    - protocol: TCP
      port: 80
YAML

# The answer: client namespace AND client label, TCP 80 only.
cat > "$DIR/policy-$GOOD.yaml" <<YAML
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: data-access-$GOOD
  namespace: $DATA_NS
spec:
  podSelector:
    matchLabels:
      app: $API
  policyTypes:
  - Ingress
  ingress:
  - from:
    - namespaceSelector:
        matchLabels:
          kubernetes.io/metadata.name: $WEB_NS
      podSelector:
        matchLabels:
          app: $CLIENT
    ports:
    - protocol: TCP
      port: 80
YAML

wait_deploy "$DATA_NS" "$API"
wait_deploy "$WEB_NS" "$CLIENT"
echo "Candidate policies written to $DIR"
