#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=ingress-lab
INGRESS_NGINX_URL=https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.11.3/deploy/static/provider/baremetal/deploy.yaml

# Install ingress-nginx only when no "nginx" IngressClass exists yet.
if ! kubectl get ingressclass nginx >/dev/null 2>&1; then
  touch "$KA_STATE/installed-ingress-nginx"
  kubectl apply -f "$INGRESS_NGINX_URL" >/dev/null
fi
kubectl -n ingress-nginx rollout status deployment/ingress-nginx-controller --timeout=300s >/dev/null

ensure_ns "$NS"
for app in app1 app2; do
kubectl apply -f - <<YAML
apiVersion: v1
kind: ConfigMap
metadata:
  name: $app-conf
  namespace: $NS
data:
  default.conf: |
    server {
      listen 80;
      location / {
        default_type text/plain;
        return 200 "$app (pod \$hostname) path \$request_uri\n";
      }
    }
---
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
      containers:
      - name: web
        image: nginx:1.27-alpine
        ports:
        - containerPort: 80
        volumeMounts:
        - name: conf
          mountPath: /etc/nginx/conf.d
      volumes:
      - name: conf
        configMap:
          name: $app-conf
---
apiVersion: v1
kind: Service
metadata:
  name: $app
  namespace: $NS
spec:
  selector: {app: $app}
  ports:
  - port: 80
YAML
done
wait_deploy "$NS" app1
wait_deploy "$NS" app2
