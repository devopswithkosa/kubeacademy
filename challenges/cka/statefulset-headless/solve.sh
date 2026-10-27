#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl apply -f - <<YAML
apiVersion: v1
kind: Service
metadata:
  name: $SVC
  namespace: $NS
spec:
  clusterIP: None
  selector:
    app: $STS
  ports:
  - name: web
    port: 80
    targetPort: 80
---
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: $STS
  namespace: $NS
spec:
  serviceName: $SVC
  replicas: $REPLICAS
  selector:
    matchLabels:
      app: $STS
  template:
    metadata:
      labels:
        app: $STS
    spec:
      containers:
      - name: nginx
        image: nginx:1.27-alpine
        ports:
        - name: web
          containerPort: 80
        volumeMounts:
        - name: $CLAIM
          mountPath: $MOUNT_PATH
  volumeClaimTemplates:
  - metadata:
      name: $CLAIM
    spec:
      accessModes: [ReadWriteOnce]
      resources:
        requests:
          storage: $SIZE
YAML
kubectl -n "$NS" rollout status "statefulset/$STS" --timeout=300s
