#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

D=deploy/$APP
T='{.spec.template.spec'
# Works for a regular container and a native sidecar (initContainers + restartPolicy: Always).
sidecar() {
  jp "$D" "$NS" "$T.containers[?(@.name==\"$SIDECAR\")]$1}$T.initContainers[?(@.name==\"$SIDECAR\")]$1}"
}
MAIN_CMD='trap "exit 0" TERM; while true; do echo "$(date) '"$APP"' GET /posts 200" >> '"$LOGFILE"'; sleep 5; done'

check_sh "Container '$SIDECAR' exists"            '[[ "$(sidecar .name)" == "$SIDECAR" ]]'
check_eq "$SIDECAR uses image busybox:stable"  busybox:stable  sidecar .image
check_sh "$SIDECAR runs tail on $LOGFILE" '
  cmd="$(sidecar ".command[*]") $(sidecar ".args[*]")"
  [[ "$cmd" == *tail* && "$cmd" == *"$LOGFILE"* ]]
'
check_sh "$SIDECAR mounts the '$MAIN' log volume at /var/log" '
  vol=$(jp "$D" "$NS" "$T.containers[?(@.name==\"$MAIN\")].volumeMounts[?(@.mountPath==\"/var/log\")].name}")
  [[ -n "$vol" && "$(sidecar ".volumeMounts[?(@.mountPath==\"/var/log\")].name")" == "$vol" ]]
'
guard_sh "Container '$MAIN' is unchanged" '
  [[ "$(jp "$D" "$NS" "$T.containers[?(@.name==\"$MAIN\")].image}")" == busybox:1.36 &&
     "$(jp "$D" "$NS" "$T.containers[?(@.name==\"$MAIN\")].command[2]}")" == "$MAIN_CMD" ]]
'
guard    "Rollout is complete"                       wait_deploy "$NS" "$APP" 90s
check_sh "A Pod with $SIDECAR is Running and Ready" '
  kubectl -n "$NS" get pods -l "app=$APP" -o jsonpath="{range .items[*]}{.status.conditions[?(@.type==\"Ready\")].status} {.spec.containers[*].name} {.spec.initContainers[*].name}{\"\\n\"}{end}" |
    grep -E "^True " | grep -qw -- "$SIDECAR"
'
check_sh "kubectl logs -c $SIDECAR shows the $APP log lines" '
  for p in $(kubectl -n "$NS" get pods -l "app=$APP" -o name); do
    kubectl -n "$NS" logs "$p" -c "$SIDECAR" --tail=20 2>/dev/null | grep -q "$APP GET" && exit 0
  done
  exit 1
'

checks_done
