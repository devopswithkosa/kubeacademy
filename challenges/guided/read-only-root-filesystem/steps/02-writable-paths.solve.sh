#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=readonly-lab

kubectl -n "$NS" patch deployment web --type=strategic -p '
spec:
  template:
    spec:
      containers:
      - name: web
        securityContext:
          readOnlyRootFilesystem: true
        volumeMounts:
        - name: tmp
          mountPath: /tmp
        - name: cache
          mountPath: /var/cache/nginx
      volumes:
      - name: tmp
        emptyDir: {}
      - name: cache
        emptyDir: {}
'
wait_deploy "$NS" web 120s

# Wait until only the new Pod is left, so "exec deploy/web" lands on it.
for _ in $(seq 1 45); do
  [[ $(kubectl -n "$NS" get pods -l app=web --no-headers 2>/dev/null | wc -l) -eq 1 ]] && break
  sleep 2
done
kubectl -n "$NS" exec deploy/web -- wget -qO- http://localhost:8080 >/dev/null
