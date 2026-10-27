#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

# Deleting the CRD deletes every Backup with it.
kubectl delete crd backups.ops.kubeacademy.io --ignore-not-found --timeout=60s >/dev/null 2>&1
kubectl delete namespace "$NS" "$OTHER_NS" --ignore-not-found --wait=false >/dev/null 2>&1
as_root rm -f "${OUTFILE:?}"
true
