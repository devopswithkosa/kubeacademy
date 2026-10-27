#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$NS"

# Replace (not apply) so a re-run drops a sidecar added in an earlier attempt.
kubectl -n "$NS" delete deployment "$APP" --ignore-not-found >/dev/null
kubectl apply -f - <<YAML >/dev/null
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $APP
  namespace: $NS
  labels: {app: $APP}
spec:
  replicas: 1
  selector:
    matchLabels: {app: $APP}
  template:
    metadata:
      labels: {app: $APP}
    spec:
      containers:
      - name: $MAIN
        image: busybox:1.36
        command:
        - /bin/sh
        - -c
        - 'trap "exit 0" TERM; while true; do echo "\$(date) $APP GET /posts 200" >> /var/log/$APP.log; sleep 5; done'
        volumeMounts:
        - name: logs
          mountPath: /var/log
      volumes:
      - name: logs
        emptyDir: {}
YAML
wait_deploy "$NS" "$APP"
