#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

C=pvc/$DB

check    "PVC '$DB' exists in '$NS'"          kubectl -n "$NS" get "$C"
check_eq "PVC access mode is ReadWriteOnce"  ReadWriteOnce  jp "$C" "$NS" '{.spec.accessModes[0]}'
check_sh "PVC requests $SIZE" '
  [[ "$(to_mebibytes "$(jp "$C" "$NS" "{.spec.resources.requests.storage}")")" == "$SIZE_MI" ]]
'
check_eq "PVC is Bound"                      Bound          jp "$C" "$NS" '{.status.phase}'
check_eq "PVC is bound to PV '$PV'" "$PV"   jp "$C" "$NS" '{.spec.volumeName}'
check_match "Deployment mounts claim '$DB'" "(^| )$DB( |\$)" \
  jp "deploy/$DB" "$NS" '{.spec.template.spec.volumes[*].persistentVolumeClaim.claimName}'
check    "Deployment rollout is complete"                    wait_deploy "$NS" "$DB" 120s
check_sh "MariaDB pod is Running and Ready" '
  kubectl -n "$NS" get pods -l "app=$DB" \
    -o jsonpath="{range .items[*]}{.status.phase} {.status.conditions[?(@.type==\"Ready\")].status}{\"\\n\"}{end}" |
    grep -q "^Running True$"
'

checks_done
