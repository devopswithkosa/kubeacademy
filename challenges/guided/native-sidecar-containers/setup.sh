#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=sidecar-lab
ensure_ns "$NS"
kubectl apply -f - <<YAML
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
  namespace: $NS
spec:
  replicas: 1
  selector:
    matchLabels: {app: web}
  template:
    metadata:
      labels: {app: web}
    spec:
      containers:
      - name: web
        image: nginx:1.27-alpine
        ports:
        - containerPort: 80
        volumeMounts:
        - name: logs
          mountPath: /var/log/nginx
      volumes:
      - name: logs
        emptyDir: {}
---
apiVersion: batch/v1
kind: Job
metadata:
  name: batch-regular
  namespace: $NS
spec:
  backoffLimit: 0
  template:
    spec:
      restartPolicy: Never
      containers:
      - name: worker
        image: busybox:1.36
        command: ["sh", "-c", "for i in 1 2 3; do echo processed batch \$i >> /data/out.log; sleep 2; done"]
        volumeMounts:
        - name: data
          mountPath: /data
      - name: shipper
        image: busybox:1.36
        command: ["sh", "-c", "tail -F /data/out.log"]
        volumeMounts:
        - name: data
          mountPath: /data
      volumes:
      - name: data
        emptyDir: {}
YAML
wait_deploy "$NS" web
