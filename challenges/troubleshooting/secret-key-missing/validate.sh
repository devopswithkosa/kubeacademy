#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

ENVPATH="{.spec.template.spec.containers[0].env[?(@.name==\"$ENV_VAR\")].valueFrom.secretKeyRef"

secret_value() {
  kubectl -n "$NS" get secret "$SECRET" -o go-template="{{index .data \"$SKEY\"}}" 2>/dev/null | base64 -d 2>/dev/null
}

check_eq "Secret $SECRET has key $SKEY with the expected value"  "$SVALUE"  secret_value
check_sh "Deployment $APP has 2 available replicas" '
  wait_deploy "$NS" "$APP" 90s &&
  [[ "$(jp "deploy/$APP" "$NS" "{.status.availableReplicas}")" == 2 ]]
'
check_eq "\$$ENV_VAR inside a running Pod is the expected value"  "$SVALUE" \
  kubectl -n "$NS" exec "deploy/$APP" -- printenv "$ENV_VAR"
guard_eq "Deployment still reads \$$ENV_VAR from Secret $SECRET, key $SKEY"  "$SECRET/$SKEY" \
  jp "deploy/$APP" "$NS" "${ENVPATH}.name}/${ENVPATH}.key}"
guard_eq "Deployment image is unchanged"          busybox:1.36  jp "deploy/$APP" "$NS" '{.spec.template.spec.containers[0].image}'
guard_eq "Deployment still wants 2 replicas"      2             jp "deploy/$APP" "$NS" '{.spec.replicas}'
guard_eq "Secret still has its username key"      "svc-$APP" \
  bash -c "kubectl -n '$NS' get secret '$SECRET' -o jsonpath='{.data.username}' | base64 -d 2>/dev/null"

checks_done
