#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n jobs-lab apply -f - <<'YAML'
apiVersion: batch/v1
kind: Job
metadata:
  name: deadline
spec:
  activeDeadlineSeconds: 15
  template:
    spec:
      restartPolicy: Never
      containers:
      - name: deadline
        image: busybox:1.36
        command: ["sleep", "300"]
YAML
kubectl -n jobs-lab wait --for=condition=Failed job/deadline --timeout=120s
