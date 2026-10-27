#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=sidecar-lab
kubectl -n "$NS" patch deployment web --type=strategic -p '
spec:
  template:
    spec:
      initContainers:
      - name: log-shipper
        image: busybox:1.36
        restartPolicy: Always
        command: ["sh", "-c", "tail -F /var/log/nginx/access.log"]
        volumeMounts:
        - name: logs
          mountPath: /var/log/nginx
'
wait_deploy "$NS" web 120s
# Wait until only the new Pod is left and its sidecar is ready.
for _ in $(seq 1 60); do
  ready=$(kubectl -n "$NS" get pods -l app=web \
    -o jsonpath='{.items[*].status.initContainerStatuses[?(@.name=="log-shipper")].ready}')
  count=$(kubectl -n "$NS" get pods -l app=web --no-headers 2>/dev/null | wc -l)
  [[ "$ready" == *true* && "$count" -eq 1 ]] && break
  sleep 2
done
