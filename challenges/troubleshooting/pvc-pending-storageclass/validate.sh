#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

CLAIM="pvc/$PVC"
DEFAULT_SC=$(default_storageclass 2>/dev/null)
SIZE_MI=$(to_mebibytes "$SIZE")

guard    "PVC '$PVC' exists"                               kubectl -n "$NS" get "$CLAIM"
check_sh "PVC uses the default StorageClass (${DEFAULT_SC:-none found})" '
  [[ -n "$DEFAULT_SC" ]] && [[ "$(jp "$CLAIM" "$NS" "{.spec.storageClassName}")" == "$DEFAULT_SC" ]]
'
guard_eq "PVC is ReadWriteOnce"          ReadWriteOnce  jp "$CLAIM" "$NS" '{.spec.accessModes[0]}'
guard_sh "PVC requests at least $SIZE" '
  (( $(to_mebibytes "$(jp "$CLAIM" "$NS" "{.spec.resources.requests.storage}")") >= SIZE_MI ))
'
guard_eq "Deployment still mounts claim '$PVC'" "$PVC" \
  jp "deploy/$DEPLOY" "$NS" '{.spec.template.spec.volumes[?(@.persistentVolumeClaim)].persistentVolumeClaim.claimName}'
guard_eq "Deployment wants 1 replica"    1              jp "deploy/$DEPLOY" "$NS" '{.spec.replicas}'
check    "Rollout completes"                            wait_deploy "$NS" "$DEPLOY" 120s
check_eq "PVC is Bound"                  Bound          jp "$CLAIM" "$NS" '{.status.phase}'
check_eq "1 replica is available"        1              jp "deploy/$DEPLOY" "$NS" '{.status.availableReplicas}'

checks_done
