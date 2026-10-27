#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=svc-lab
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: Service
metadata:
  name: web-nodeport
  namespace: svc-lab
spec:
  type: NodePort
  selector:
    app: web
  ports:
  - port: 80
    targetPort: 80
    nodePort: 30080
YAML

ip=$(ka_node_ip "$(ka_worker)")
for _ in $(seq 1 30); do
  curl -s -m 5 "http://$ip:30080" 2>/dev/null | grep -qi nginx && exit 0
  sleep 2
done
echo "NodePort 30080 never answered on $ip" >&2
exit 1
