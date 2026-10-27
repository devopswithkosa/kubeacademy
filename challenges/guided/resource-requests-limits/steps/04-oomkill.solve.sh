#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: hog
  namespace: qos-lab
spec:
  containers:
  - name: hog
    image: busybox:1.36
    command: ["dd", "if=/dev/zero", "of=/dev/null", "bs=104857600", "count=1"]
    resources:
      requests: {cpu: 50m, memory: 32Mi}
      limits:   {cpu: 50m, memory: 32Mi}
YAML
# Wait until the container has been OOMKilled at least once.
for _ in $(seq 1 60); do
  r=$(kubectl -n qos-lab get pod hog -o jsonpath='{.status.containerStatuses[0].lastState.terminated.reason} {.status.containerStatuses[0].state.terminated.reason}' 2>/dev/null || true)
  [[ "$r" == *OOMKilled* ]] && break
  sleep 2
done
