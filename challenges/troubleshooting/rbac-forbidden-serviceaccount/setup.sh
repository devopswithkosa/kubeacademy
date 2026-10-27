#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$NS"
kubectl -n "$NS" delete rolebinding "$BINDING" --ignore-not-found >/dev/null
kubectl -n "$NS" delete role "$ROLE" --ignore-not-found >/dev/null

kubectl apply -f - <<YAML
apiVersion: v1
kind: ServiceAccount
metadata:
  name: $SA
  namespace: $NS
YAML

# The runner talks to the API with curl and its ServiceAccount token, like in-cluster client libraries do
# (via the KUBERNETES_SERVICE_* env vars, so it does not depend on cluster DNS).
# The variant values reach the script as env vars.
RUNNER_SCRIPT=$(cat <<'SCRIPT'
SA=/var/run/secrets/kubernetes.io/serviceaccount
while true; do
  URL=https://$KUBERNETES_SERVICE_HOST:$KUBERNETES_SERVICE_PORT/api/v1/namespaces/$TARGET_NS/$RESOURCE
  OUT=$(curl -sS --cacert $SA/ca.crt -H "Authorization: Bearer $(cat $SA/token)" "$URL" 2>&1)
  if echo "$OUT" | grep -q "\"kind\": *\"$LIST_KIND\""; then
    echo "$(date -u +%FT%TZ) OK: listed $(echo "$OUT" | grep -o '"creationTimestamp"' | wc -l) $RESOURCE in $TARGET_NS"
  else
    MSG=$(echo "$OUT" | grep '"message"' | sed 's/^ *//')
    echo "$(date -u +%FT%TZ) ERROR: ${MSG:-$OUT}"
  fi
  sleep 10
done
SCRIPT
)
RUNNER_SCRIPT=$(sed 's/^/          /' <<<"$RUNNER_SCRIPT")

kubectl -n "$NS" apply -f - <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $RUNNER
spec:
  replicas: 1
  selector:
    matchLabels: {app: $RUNNER}
  template:
    metadata:
      labels: {app: $RUNNER}
    spec:
      serviceAccountName: $SA
      containers:
      - name: runner
        image: curlimages/curl:8.10.1
        env:
        - {name: TARGET_NS, value: "$NS"}
        - {name: RESOURCE, value: "$RESOURCE"}
        - {name: LIST_KIND, value: "$LIST_KIND"}
        command:
        - sh
        - -c
        - |
$RUNNER_SCRIPT
YAML
wait_deploy "$NS" "$RUNNER"
