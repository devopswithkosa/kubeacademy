#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$NS"
ensure_ns "$CLIENT_NS"
ensure_ns "$DB_NS"
# Re-runs: no policies yet.
for ns in "$NS" "$CLIENT_NS" "$DB_NS"; do
  kubectl -n "$ns" delete networkpolicy --all >/dev/null
done

# server <name> <namespace> <labels> <port>: busybox httpd on <port> and on 9000
server() {
  cat <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $1
  namespace: $2
spec:
  replicas: 1
  selector:
    matchLabels: {app: $1}
  template:
    metadata:
      labels: {$3}
    spec:
      containers:
      - name: $1
        image: busybox:1.36
        command: ["sh", "-c", "mkdir -p /www && echo $1 > /www/index.html && httpd -p 9000 -h /www && exec httpd -f -p $4 -h /www"]
        ports:
        - containerPort: $4
        - containerPort: 9000
        resources:
          requests: {cpu: 5m, memory: 8Mi}
---
YAML
}
sleeper() {
  cat <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $1
  namespace: $2
spec:
  replicas: 1
  selector:
    matchLabels: {app: $1}
  template:
    metadata:
      labels: {$3}
    spec:
      containers:
      - name: $1
        image: busybox:1.36
        command: ["sh", "-c", "while true; do sleep 3600; done"]
        resources:
          requests: {cpu: 5m, memory: 8Mi}
---
YAML
}

{
  server  "$APP"       "$NS"        "app: $APP"                 "$PORT"
  server  db           "$DB_NS"     "app: db"                   "$DB_PORT"
  server  web          "$CLIENT_NS" "app: web"                  80
  sleeper client       "$CLIENT_NS" "app: client, role: $ROLE"
  sleeper batch-runner "$CLIENT_NS" "app: batch-runner, role: batch"
  cat <<YAML
apiVersion: v1
kind: Service
metadata:
  name: $APP
  namespace: $NS
spec:
  selector: {app: $APP}
  ports:
  - {name: http, port: $PORT, targetPort: $PORT}
---
apiVersion: v1
kind: Service
metadata:
  name: db
  namespace: $DB_NS
spec:
  selector: {app: db}
  ports:
  - {name: db, port: $DB_PORT, targetPort: $DB_PORT}
  - {name: admin, port: 9000, targetPort: 9000}
---
apiVersion: v1
kind: Service
metadata:
  name: web
  namespace: $CLIENT_NS
spec:
  selector: {app: web}
  ports:
  - {name: http, port: 80, targetPort: 80}
YAML
} | kubectl apply -f - >/dev/null

wait_deploy "$NS" "$APP" 180s
wait_deploy "$DB_NS" db 180s
wait_deploy "$CLIENT_NS" web 180s
wait_deploy "$CLIENT_NS" client 180s
wait_deploy "$CLIENT_NS" batch-runner 180s
