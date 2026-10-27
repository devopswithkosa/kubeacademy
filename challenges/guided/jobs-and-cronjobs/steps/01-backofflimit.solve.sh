#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n jobs-lab apply -f - <<'YAML'
apiVersion: batch/v1
kind: Job
metadata:
  name: flaky
spec:
  backoffLimit: 2
  template:
    spec:
      restartPolicy: Never
      containers:
      - name: flaky
        image: busybox:1.36
        command: ["sh", "-c", "echo failing; exit 1"]
YAML
kubectl -n jobs-lab wait --for=condition=Failed job/flaky --timeout=240s
