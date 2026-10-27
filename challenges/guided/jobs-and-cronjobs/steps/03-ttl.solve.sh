#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n jobs-lab apply -f - <<'YAML'
apiVersion: batch/v1
kind: Job
metadata:
  name: tidy
spec:
  ttlSecondsAfterFinished: 300
  template:
    spec:
      restartPolicy: Never
      containers:
      - name: tidy
        image: busybox:1.36
        command: ["sh", "-c", "echo done"]
YAML
kubectl -n jobs-lab wait --for=condition=Complete job/tidy --timeout=120s
