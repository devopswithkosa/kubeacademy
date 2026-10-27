#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=automount-lab
ensure_ns "$NS"
kubectl -n "$NS" delete serviceaccount web --ignore-not-found >/dev/null
kubectl -n "$NS" delete deployment web metrics-agent api-client --ignore-not-found >/dev/null
kubectl -n "$NS" create serviceaccount web
for app in web metrics-agent api-client; do
  sa=web; image=nginx:1.27-alpine; cmd=""
  [[ $app == metrics-agent ]] && sa=default
  [[ $app == api-client ]] && { image=curlimages/curl:8.10.1; cmd='command: ["sleep", "1000000"]'; }
  kubectl apply -f - <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $app
  namespace: $NS
spec:
  replicas: 1
  selector:
    matchLabels: {app: $app}
  template:
    metadata:
      labels: {app: $app}
    spec:
      serviceAccountName: $sa
      containers:
      - name: $app
        image: $image
        $cmd
YAML
done
for app in web metrics-agent api-client; do wait_deploy "$NS" "$app"; done
