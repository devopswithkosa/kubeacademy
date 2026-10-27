#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n "$NS" patch deploy "$DEPLOY" -p "
{\"spec\":{\"template\":{\"spec\":{\"containers\":[{\"name\":\"nginx\",
  \"ports\":[{\"name\":\"$PORT_NAME\",\"containerPort\":80,\"protocol\":\"TCP\"}]}]}}}}"
kubectl -n "$NS" rollout status deploy "$DEPLOY" --timeout=180s

kubectl apply -f - <<YAML
apiVersion: v1
kind: Service
metadata:
  name: $SVC
  namespace: $NS
spec:
  type: NodePort
  selector: {app: $DEPLOY}
  ports:
  - protocol: TCP
    port: $SVC_PORT
    targetPort: 80
    nodePort: $NODE_PORT
YAML

NODE_IP=$(ka_node_ip "$(ka_worker)")
for _ in $(seq 1 30); do
  ready=$(kubectl -n "$NS" get endpointslices -l "kubernetes.io/service-name=$SVC" \
    -o jsonpath='{range .items[*].endpoints[?(@.conditions.ready==true)]}{.addresses[0]}{"\n"}{end}' | grep -c . || true)
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "http://$NODE_IP:$NODE_PORT" || true)
  [[ "$ready" == 2 && "$code" == 200 ]] && break
  sleep 3
done
echo "ready endpoints: $ready, curl $NODE_IP:$NODE_PORT -> $code"
[[ "$ready" == 2 && "$code" == 200 ]]
