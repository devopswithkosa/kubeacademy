#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

P="pod/$APP"
INIT_VOLS=" $(jp "$P" "$NS" "{.spec.initContainers[?(@.name==\"$INIT_NAME\")].volumeMounts[*].name}") "
# name|mountPath for every mount of the regular containers
MAIN_MOUNTS=$(jp "$P" "$NS" '{range .spec.containers[*].volumeMounts[*]}{.name}|{.mountPath}{"\n"}{end}')
WEB_VOL=$(awk -F"|" -v p="$WEB_ROOT" '{ m=$2; sub(/\/$/, "", m) } m == p { print $1; exit }' <<<"$MAIN_MOUNTS")

check_eq "Pod $APP has init container $INIT_NAME (busybox:1.36)"  busybox:1.36 \
  jp "$P" "$NS" "{.spec.initContainers[?(@.name==\"$INIT_NAME\")].image}"
check_eq "Init container $INIT_NAME completed (exit code 0)"  0 \
  jp "$P" "$NS" "{.status.initContainerStatuses[?(@.name==\"$INIT_NAME\")].state.terminated.exitCode}"
check_sh "An emptyDir is mounted by $INIT_NAME and at $WEB_ROOT in nginx" '
  [[ -n "$WEB_VOL" && "$INIT_VOLS" == *" $WEB_VOL "* ]] &&
  [[ -n "$(jp "$P" "$NS" "{.spec.volumes[?(@.name==\"$WEB_VOL\")].emptyDir}")" ]] &&
  [[ "$(jp "$P" "$NS" "{.spec.containers[*].image}")" == *nginx:1.27-alpine* ]]
'
check_sh "Pod $APP is Running and Ready" '
  command kubectl -n "$NS" wait --for=condition=Ready "$P" --timeout=60s
'
check_sh "HTTP on port 80 of the Pod returns \"$CONTENT\"" '
  out=$(kubectl -n "$NS" exec "$APP" -- wget -qO- -T 5 http://127.0.0.1:80/ 2>/dev/null)
  [[ "$(printf "%s" "$out" | sed "s/[[:space:]]*\$//")" == "$CONTENT" ]]
'

checks_done
