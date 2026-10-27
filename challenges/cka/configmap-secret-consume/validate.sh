#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

P="pod/$POD"
# name|secretName|configMapName for every volume, name|mountPath|readOnly for every mount
VOLS=$(jp "$P" "$NS" '{range .spec.volumes[*]}{.name}|{.secret.secretName}|{.configMap.name}{"\n"}{end}')
MOUNTS=$(jp "$P" "$NS" '{range .spec.containers[*].volumeMounts[*]}{.name}|{.mountPath}|{.readOnly}{"\n"}{end}')

# mount_line <path> -> the "name|path|readOnly" line for that mount path (trailing / ignored)
mount_line() { awk -F"|" -v p="${1%/}" '{ m=$2; sub(/\/$/, "", m) } m == p { print; exit }' <<<"$MOUNTS"; }
vol_of() { local l; l=$(mount_line "$1"); echo "${l%%|*}"; }
in_pod() { kubectl -n "$NS" exec "$POD" -- "$@" 2>/dev/null; }

check_eq "ConfigMap $CM has LOG_LEVEL=$LOG_LEVEL"  "$LOG_LEVEL"  jp "cm/$CM" "$NS" '{.data.LOG_LEVEL}'
check_eq "ConfigMap $CM has APP_MODE=$APP_MODE"    "$APP_MODE"   jp "cm/$CM" "$NS" '{.data.APP_MODE}'
check_sh "Secret $SECRET has password=$SECRET_VALUE" '
  [[ "$(jp "secret/$SECRET" "$NS" "{.data.password}" | base64 -d)" == "$SECRET_VALUE" ]]
'
check_sh "Pod $POD is Running and Ready" '
  command kubectl -n "$NS" wait --for=condition=Ready "$P" --timeout=60s
'
check_eq "$ENVNAME comes from ConfigMap $CM key LOG_LEVEL"  "$CM/LOG_LEVEL" \
  jp "$P" "$NS" "{range .spec.containers[*].env[?(@.name==\"$ENVNAME\")]}{.valueFrom.configMapKeyRef.name}/{.valueFrom.configMapKeyRef.key}{end}"
check_eq "\$$ENVNAME is '$LOG_LEVEL' inside the Pod"  "$LOG_LEVEL"  in_pod printenv "$ENVNAME"
check_sh "Secret $SECRET is mounted read-only at $SECRET_MOUNT" '
  v=$(vol_of "$SECRET_MOUNT")
  [[ -n "$v" && "$(mount_line "$SECRET_MOUNT" | cut -d"|" -f3)" == true ]] &&
  grep -qx "$v|$SECRET|" <<<"$VOLS"
'
check_eq "$SECRET_MOUNT/password contains the secret"  "$SECRET_VALUE"  in_pod cat "$SECRET_MOUNT/password"
check_sh "ConfigMap $CM is mounted as files at $CONFIG_MOUNT" '
  v=$(vol_of "$CONFIG_MOUNT")
  [[ -n "$v" ]] && grep -qx "$v||$CM" <<<"$VOLS" &&
  [[ "$(in_pod cat "$CONFIG_MOUNT/APP_MODE")" == "$APP_MODE" &&
     "$(in_pod cat "$CONFIG_MOUNT/LOG_LEVEL")" == "$LOG_LEVEL" ]]
'

checks_done
