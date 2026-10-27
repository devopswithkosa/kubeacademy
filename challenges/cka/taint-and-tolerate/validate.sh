#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

P=pod/$POD
WORKER=$(ka_worker)

TAINTS=$(jp "node/$WORKER" "" "{range .spec.taints[?(@.key==\"$TAINT_KEY\")]}{.value}:{.effect}{\"\\n\"}{end}")
# key|operator|value|effect for every toleration on the Pod
TOLS=$(jp "$P" "$NS" '{range .spec.tolerations[*]}{.key}|{.operator}|{.value}|{.effect}{"\n"}{end}')

check_eq "$WORKER has taint $TAINT_KEY=$TAINT_VALUE:NoSchedule"  "$TAINT_VALUE:NoSchedule"  echo "${TAINTS%$'\n'}"
check    "Pod '$POD' exists in '$NS'"  kubectl -n "$NS" get "$P"
check_eq "Pod uses image nginx:1.27-alpine"  nginx:1.27-alpine  jp "$P" "$NS" '{.spec.containers[0].image}'
check_sh "Pod tolerates $TAINT_KEY=$TAINT_VALUE:NoSchedule" '
  grep -Eq "^$TAINT_KEY\|(Equal)?\|$TAINT_VALUE\|(NoSchedule)?$|^$TAINT_KEY\|Exists\|\|(NoSchedule)?$|^\|Exists\|\|(NoSchedule)?$" <<<"$TOLS"
'
check_sh "Pod is Running and Ready" '
  command kubectl -n "$NS" wait --for=condition=Ready "$P" --timeout=60s
'
check_eq "Pod runs on $WORKER"  "$WORKER"  jp "$P" "$NS" '{.spec.nodeName}'

checks_done
