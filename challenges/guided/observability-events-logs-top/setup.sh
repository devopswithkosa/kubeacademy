#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=obs-lab
ensure_ns "$NS"
ensure_metrics_server

kubectl apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
  namespace: obs-lab
spec:
  replicas: 2
  selector:
    matchLabels: {app: web}
  template:
    metadata:
      labels: {app: web}
    spec:
      terminationGracePeriodSeconds: 2
      containers:
      - name: nginx
        image: nginx:1.27-alpine
      - name: logger
        image: busybox:1.36
        command: ["sh", "-c", "i=0; while true; do i=$((i+1)); echo \"$(date +%T) tick $i from $HOSTNAME\"; sleep 2; done"]
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: frontend
  namespace: obs-lab
spec:
  replicas: 1
  selector:
    matchLabels: {app: frontend}
  template:
    metadata:
      labels: {app: frontend}
    spec:
      containers:
      - name: frontend
        image: nginx:1.27-alpne
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: worker
  namespace: obs-lab
spec:
  replicas: 1
  selector:
    matchLabels: {app: worker}
  template:
    metadata:
      labels: {app: worker}
    spec:
      terminationGracePeriodSeconds: 2
      containers:
      - name: worker
        image: busybox:1.36
        command:
        - sh
        - -c
        - |
          echo "worker starting, reading configuration"
          if [ -z "$APP_MODE" ]; then
            echo "FATAL: environment variable APP_MODE is not set (expected batch or stream)"
            exit 1
          fi
          while true; do echo "worker running in $APP_MODE mode"; sleep 5; done
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
  namespace: obs-lab
spec:
  replicas: 1
  selector:
    matchLabels: {app: api}
  template:
    metadata:
      labels: {app: api}
    spec:
      containers:
      - name: api
        image: nginx:1.27-alpine
        resources:
          requests: {cpu: 10m, memory: 16Mi}
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: reporter
  namespace: obs-lab
spec:
  replicas: 1
  selector:
    matchLabels: {app: reporter}
  template:
    metadata:
      labels: {app: reporter}
    spec:
      terminationGracePeriodSeconds: 1
      containers:
      - name: reporter
        image: busybox:1.36
        command: ["sh", "-c", "while true; do :; done"]
        resources:
          requests: {cpu: 50m}
          limits: {cpu: 200m}
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: cache
  namespace: obs-lab
spec:
  replicas: 1
  selector:
    matchLabels: {app: cache}
  template:
    metadata:
      labels: {app: cache}
    spec:
      containers:
      - name: cache
        image: nginx:1.27-alpine
        resources:
          requests: {cpu: 10m, memory: 16Mi}
YAML
for d in web api reporter cache; do wait_deploy "$NS" "$d"; done
