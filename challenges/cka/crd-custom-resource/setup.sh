#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl apply -f - >/dev/null <<'YAML'
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: backups.ops.kubeacademy.io
spec:
  group: ops.kubeacademy.io
  scope: Namespaced
  names:
    plural: backups
    singular: backup
    kind: Backup
    shortNames: [bkp]
  versions:
  - name: v1
    served: true
    storage: true
    schema:
      openAPIV3Schema:
        type: object
        properties:
          spec:
            type: object
            required: [schedule, retention]
            properties:
              schedule:
                type: string
                description: Cron expression for when the backup runs.
              retention:
                type: integer
                minimum: 1
                description: Number of backups to keep.
    additionalPrinterColumns:
    - name: Schedule
      type: string
      jsonPath: .spec.schedule
    - name: Retention
      type: integer
      jsonPath: .spec.retention
    - name: Age
      type: date
      jsonPath: .metadata.creationTimestamp
YAML
kubectl wait --for=condition=Established crd/backups.ops.kubeacademy.io --timeout=60s >/dev/null

ensure_ns "$NS"
ensure_ns "$OTHER_NS"
kubectl apply -f - >/dev/null <<YAML
apiVersion: ops.kubeacademy.io/v1
kind: Backup
metadata:
  name: legacy-weekly
  namespace: $NS
spec:
  schedule: "0 3 * * 0"
  retention: 4
---
apiVersion: ops.kubeacademy.io/v1
kind: Backup
metadata:
  name: archive-monthly
  namespace: $OTHER_NS
spec:
  schedule: "0 4 1 * *"
  retention: 12
YAML

# Start clean on a re-run.
kubectl -n "$NS" delete backups.ops.kubeacademy.io "$NAME" --ignore-not-found >/dev/null
as_root rm -f "$OUTFILE"
