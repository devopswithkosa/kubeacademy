#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

SUBJECT="system:serviceaccount:$NS:$SA"

can()    { kubectl auth can-i "$@" --as="$SUBJECT" >/dev/null 2>&1; }
cannot() { ! can "$@"; }

check    "Role '$ROLE' exists in $NS"                       kubectl -n "$NS" get role "$ROLE"
check_sh "RoleBinding '$BINDING' binds Role $ROLE to SA $SA" '
  [[ "$(jp "rolebinding/$BINDING" "$NS" "{.roleRef.kind}/{.roleRef.name}")" == "Role/$ROLE" ]] &&
  jp "rolebinding/$BINDING" "$NS" "{range .subjects[*]}{.kind}/{.namespace}/{.name}{\"\n\"}{end}" |
    grep -qx "ServiceAccount/$NS/$SA"
'
check    "$SA can list $RESOURCE in $NS"                    can list "$RESOURCE" -n "$NS"
check    "$SA can get $RESOURCE in $NS"                     can get "$RESOURCE" -n "$NS"
check    "$SA can watch $RESOURCE in $NS"                   can watch "$RESOURCE" -n "$NS"
guard    "$SA can NOT delete $RESOURCE in $NS"              cannot delete "$RESOURCE" -n "$NS"
guard    "$SA can NOT list secrets in $NS"                  cannot list secrets -n "$NS"
guard    "$SA can NOT list $RESOURCE in kube-system"        cannot list "$RESOURCE" -n kube-system
guard_eq "$RUNNER still runs as '$SA'"  "$SA"  jp "deploy/$RUNNER" "$NS" '{.spec.template.spec.serviceAccountName}'
check_sh "$RUNNER logs list $RESOURCE successfully" '
  for i in $(seq 1 6); do
    kubectl -n "$NS" logs "deploy/$RUNNER" --tail=1 2>/dev/null | grep -q "OK: listed" && exit 0
    sleep 5
  done
  exit 1
'

checks_done
