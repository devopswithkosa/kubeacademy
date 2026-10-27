#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=sidecar-lab
kubectl -n "$NS" apply -f - <<'YAML'
apiVersion: batch/v1
kind: Job
metadata:
  name: batch-native
spec:
  backoffLimit: 0
  template:
    spec:
      restartPolicy: Never
      initContainers:
      - name: shipper
        image: busybox:1.36
        restartPolicy: Always
        command: ["sh", "-c", "tail -F /data/out.log"]
        volumeMounts:
        - name: data
          mountPath: /data
      containers:
      - name: worker
        image: busybox:1.36
        command: ["sh", "-c", "for i in 1 2 3; do echo processed batch $i >> /data/out.log; sleep 2; done"]
        volumeMounts:
        - name: data
          mountPath: /data
      volumes:
      - name: data
        emptyDir: {}
YAML
kubectl -n "$NS" delete job batch-regular --ignore-not-found --wait=true
kubectl -n "$NS" wait --for=condition=complete job/batch-native --timeout=120s
