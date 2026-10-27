#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl apply -f - <<YAML
apiVersion: ops.kubeacademy.io/v1
kind: Backup
metadata:
  name: $NAME
  namespace: $NS
spec:
  schedule: "$SCHEDULE"
  retention: $RETENTION
YAML

kubectl get backups -A | as_root tee "$OUTFILE" >/dev/null
