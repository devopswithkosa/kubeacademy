#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

H=hpa/$HPA

check    "HPA '$HPA' exists in '$NS'"        kubectl -n "$NS" get "$H"
check_eq "Targets kind Deployment"          Deployment     jp "$H" "$NS" '{.spec.scaleTargetRef.kind}'
check_eq "Targets '$APP'"         "$APP" jp "$H" "$NS" '{.spec.scaleTargetRef.name}'
check_eq "CPU target is $CPU_PCT% utilisation"    "$CPU_PCT"  jp "$H" "$NS" '{.spec.metrics[?(@.resource.name=="cpu")].resource.target.averageUtilization}'
check_eq "minReplicas is $MIN_REPLICAS"                 "$MIN_REPLICAS"   jp "$H" "$NS" '{.spec.minReplicas}'
check_eq "maxReplicas is $MAX_REPLICAS"                 "$MAX_REPLICAS"   jp "$H" "$NS" '{.spec.maxReplicas}'
check_eq "Scale-down stabilization is ${WINDOW}s"  "$WINDOW"  jp "$H" "$NS" '{.spec.behavior.scaleDown.stabilizationWindowSeconds}'

checks_done
