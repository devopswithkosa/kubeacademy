#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

V="pv/$PV"
C="pvc/$PVC"
P="pod/$POD"
NODE=$(jp "$P" "$NS" '{.spec.nodeName}')

check    "PersistentVolume $PV exists"                                 kubectl get "$V"
check_eq "$PV uses hostPath $HOST_DIR"           "$HOST_DIR"          jp "$V" "" '{.spec.hostPath.path}'
check_sh "$PV has capacity $SIZE" '
  [[ "$(to_mebibytes "$(jp "$V" "" "{.spec.capacity.storage}")")" == "$(to_mebibytes "$SIZE")" ]]
'
check_match "$PV allows $ACCESS_MODE"            "(^| )$ACCESS_MODE( |\$)" jp "$V" "" '{.spec.accessModes[*]}'
check_eq "$PV has storageClassName $SC_NAME"     "$SC_NAME"           jp "$V" "" '{.spec.storageClassName}'
check_eq "$PV reclaim policy is Retain"          Retain               jp "$V" "" '{.spec.persistentVolumeReclaimPolicy}'
check_sh "PVC $PVC (class $SC_NAME) and PV $PV are Bound to each other" '
  [[ "$(jp "$C" "$NS" "{.status.phase}|{.spec.volumeName}|{.spec.storageClassName}")" == "Bound|$PV|$SC_NAME" &&
     "$(jp "$V" "" "{.status.phase}|{.spec.claimRef.namespace}/{.spec.claimRef.name}")" == "Bound|$NS/$PVC" ]]
'
check_sh "Pod $POD is Running with claim $PVC mounted at $MOUNT" '
  command kubectl -n "$NS" wait --for=condition=Ready "$P" --timeout=60s >/dev/null &&
  vol=$(jp "$P" "$NS" "{.spec.volumes[?(@.persistentVolumeClaim.claimName==\"$PVC\")].name}") &&
  [[ -n "$vol" ]] &&
  jp "$P" "$NS" "{range .spec.containers[*].volumeMounts[*]}{.name}|{.mountPath}{\"\\n\"}{end}" |
    sed "s|/\$||" | grep -qx "$vol|${MOUNT%/}"
'
check_sh "$HOST_DIR/$FILE_NAME on node ${NODE:-?} contains '$FILE_TEXT'" '
  [[ -n "$NODE" && "$(on_node "$NODE" "cat '\''$HOST_DIR/$FILE_NAME'\''" 2>/dev/null)" == "$FILE_TEXT" ]]
'

checks_done
