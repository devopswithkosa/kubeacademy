#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NP="networkpolicy/$POLICY"
PROBE_NS="netpol-write-probe-$$"
TYPES=" $(jp "$NP" "$NS" '{.spec.policyTypes[*]}') "
HAS_POLICY=false; kubectl -n "$NS" get "$NP" >/dev/null 2>&1 && HAS_POLICY=true

APP_URL="http://$APP.$NS.svc.cluster.local:$PORT/"
DB_URL="http://db.$DB_NS.svc.cluster.local:$DB_PORT/"
APP_IP=$(kubectl -n "$NS" get pods -l "app=$APP" -o jsonpath='{.items[0].status.podIP}' 2>/dev/null)
DB_IP=$(kubectl -n "$DB_NS" get pods -l app=db -o jsonpath='{.items[0].status.podIP}' 2>/dev/null)
WEB_IP=$(jp svc/web "$CLIENT_NS" '{.spec.clusterIP}')

# fetch <namespace> <pod|deploy/x> <url> -> OK or BLOCKED; prints nothing if the exec itself failed,
# so a broken probe never counts as "blocked".
fetch() {
  kubectl -n "$1" exec "$2" -- sh -c \
    "timeout 6 wget -q -T 4 -O /dev/null '$3' >/dev/null 2>&1 && echo OK || echo BLOCKED" 2>/dev/null
}
dns_lookup() {
  kubectl -n "$NS" exec "deploy/$APP" -- sh -c \
    "timeout 6 nslookup kubernetes.default.svc.cluster.local >/dev/null 2>&1 && echo OK || echo BLOCKED" 2>/dev/null
}

cleanup_probe() { command kubectl delete ns "$PROBE_NS" --ignore-not-found --wait=false >/dev/null 2>&1; }
trap cleanup_probe EXIT

# A Pod with the right role but in the wrong namespace.
kubectl apply -f - >/dev/null 2>&1 <<YAML
apiVersion: v1
kind: Namespace
metadata:
  name: $PROBE_NS
  labels: {ka-probe: netpol-write}
---
apiVersion: v1
kind: Pod
metadata:
  name: probe
  namespace: $PROBE_NS
  labels: {role: $ROLE}
spec:
  containers:
  - name: probe
    image: busybox:1.36
    command: ["sh", "-c", "sleep 300"]
YAML
command kubectl -n "$PROBE_NS" wait --for=condition=Ready pod/probe --timeout=60s >/dev/null 2>&1

check_eq "NetworkPolicy $POLICY in $NS selects app=$APP"  "$APP"  jp "$NP" "$NS" '{.spec.podSelector.matchLabels.app}'
check_sh "$POLICY restricts both Ingress and Egress" '[[ "$TYPES" == *" Ingress "* && "$TYPES" == *" Egress "* ]]'

# --- ingress
check_sh "Ingress: client (role=$ROLE in $CLIENT_NS) reaches $APP on TCP $PORT" '
  $HAS_POLICY && [[ "$TYPES" == *" Ingress "* ]] &&
  [[ "$(fetch "$CLIENT_NS" deploy/client "$APP_URL")" == OK ]]
'
check_eq "Ingress: batch-runner (role=batch in $CLIENT_NS) is blocked"  BLOCKED \
  fetch "$CLIENT_NS" deploy/batch-runner "$APP_URL"
check_eq "Ingress: a role=$ROLE Pod in another namespace is blocked"   BLOCKED \
  fetch "$PROBE_NS" probe "$APP_URL"
check_eq "Ingress: client is blocked on another port (TCP 9000)"      BLOCKED \
  fetch "$CLIENT_NS" deploy/client "http://$APP_IP:9000/"

# --- egress
check_sh "Egress: DNS lookups from $APP work" '
  $HAS_POLICY && [[ "$TYPES" == *" Egress "* ]] && [[ "$(dns_lookup)" == OK ]]
'
check_sh "Egress: $APP reaches db.$DB_NS on TCP $DB_PORT" '
  $HAS_POLICY && [[ "$TYPES" == *" Egress "* ]] &&
  [[ "$(fetch "$NS" "deploy/$APP" "$DB_URL")" == OK ]]
'
check_eq "Egress: db Pod on another port (TCP 9000) is blocked"       BLOCKED \
  fetch "$NS" "deploy/$APP" "http://$DB_IP:9000/"
check_eq "Egress: other namespaces ($CLIENT_NS/web) are blocked"      BLOCKED \
  fetch "$NS" "deploy/$APP" "http://$WEB_IP/"

guard_sh "No other NetworkPolicy in $NS" '
  [[ "$(kubectl -n "$NS" get networkpolicy -o name | grep -vx "networkpolicy.networking.k8s.io/$POLICY" | grep -c .)" == 0 ]]
'

checks_done
