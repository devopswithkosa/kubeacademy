#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n "$NS" expose deployment echo --name "$SVC" \
  --type NodePort --port "$SVC_PORT" --target-port 8080 --dry-run=client -o yaml | kubectl apply -f -

kubectl -n "$NS" create ingress echo \
  --rule="$ING_HOST$ING_PATH*=$SVC:$SVC_PORT" --dry-run=client -o yaml | kubectl apply -f -

wait_deploy "$NS" echo 180s
NODE_PORT=$(kubectl -n "$NS" get svc "$SVC" -o jsonpath="{.spec.ports[?(@.port==$SVC_PORT)].nodePort}")
NODE_IP=$(ka_node_ip "$(ka_worker)")
for _ in $(seq 1 30); do
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "http://$NODE_IP:$NODE_PORT$ING_PATH" || true)
  [[ "$code" == 200 ]] && break
  sleep 3
done
echo "curl http://$NODE_IP:$NODE_PORT$ING_PATH -> $code"
[[ "$code" == 200 ]]
