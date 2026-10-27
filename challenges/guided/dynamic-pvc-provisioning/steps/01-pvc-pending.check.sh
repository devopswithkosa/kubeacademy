#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=pvc-lab
default_sc=$(kubectl get storageclass \
  -o jsonpath='{.items[?(@.metadata.annotations.storageclass\.kubernetes\.io/is-default-class=="true")].metadata.name}' 2>/dev/null)

check    "PVC data exists"                      kubectl -n "$NS" get pvc data
check_eq "Requests 200Mi" 200Mi                 jp pvc/data "$NS" '{.spec.resources.requests.storage}'
check_eq "Uses the default StorageClass (${default_sc:-none})" "$default_sc" jp pvc/data "$NS" '{.spec.storageClassName}'
check_match "PVC is Pending (waiting for a consumer)" '^(Pending|Bound)$' jp pvc/data "$NS" '{.status.phase}'

checks_done
