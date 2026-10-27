#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=$DATA_NS
URL=http://$API.$DATA_NS
PROBE_NS="netpol-probe-$$"

http_code() {  # http_code <namespace> <pod|deploy/x>
  kubectl -n "$1" exec "$2" -- curl -s -o /dev/null -w '%{http_code}' --max-time 4 "$URL" 2>/dev/null
}

# Two temporary probes that the right policy must block but a looser one would let in:
#  - a Pod in $WEB_NS WITHOUT app=$CLIENT   (allowed by the namespace-OR-ipBlock policy)
#  - a Pod labelled app=$CLIENT in another namespace (allowed only by a too-loose policy)
cleanup_probe() {
  command kubectl delete ns "$PROBE_NS" --ignore-not-found --wait=false >/dev/null 2>&1
  command kubectl -n "$WEB_NS" delete pod netpol-probe --ignore-not-found --wait=false >/dev/null 2>&1
}
trap cleanup_probe EXIT

kubectl apply -f - >/dev/null 2>&1 <<YAML
apiVersion: v1
kind: Namespace
metadata:
  name: $PROBE_NS
  labels: {ka-probe: netpol}
---
apiVersion: v1
kind: Pod
metadata:
  name: netpol-probe
  namespace: $PROBE_NS
  labels: {app: $CLIENT}
spec:
  containers:
  - name: curl
    image: curlimages/curl:8.10.1
    command: ["sh", "-c", "sleep 300"]
---
apiVersion: v1
kind: Pod
metadata:
  name: netpol-probe
  namespace: $WEB_NS
  labels: {app: netpol-probe}
spec:
  containers:
  - name: curl
    image: curlimages/curl:8.10.1
    command: ["sh", "-c", "sleep 300"]
YAML
command kubectl -n "$PROBE_NS" wait --for=condition=Ready pod/netpol-probe --timeout=60s >/dev/null 2>&1
command kubectl -n "$WEB_NS" wait --for=condition=Ready pod/netpol-probe --timeout=60s >/dev/null 2>&1

GP=data-access-$GOOD
check    "Policy $GP is deployed in $NS"          kubectl -n "$NS" get networkpolicy "$GP"
guard_sh "Policy data-access-$OPEN is NOT deployed" '! kubectl -n "$NS" get networkpolicy "data-access-$OPEN"'
guard_sh "Policy data-access-$WIDE is NOT deployed" '! kubectl -n "$NS" get networkpolicy "data-access-$WIDE"'
check_sh "$GP still allows only $WEB_NS AND app=$CLIENT on TCP 80" '
  p=networkpolicy/$GP
  [[ "$(jp $p "$NS" "{.spec.podSelector.matchLabels.app}")" == "$API" &&
     "$(jp $p "$NS" "{.spec.ingress[0].from[0].namespaceSelector.matchLabels.kubernetes\.io/metadata\.name}")" == "$WEB_NS" &&
     "$(jp $p "$NS" "{.spec.ingress[0].from[0].podSelector.matchLabels.app}")" == "$CLIENT" &&
     "$(jp $p "$NS" "{.spec.ingress[0].ports[0].port}")" == 80 ]]
'
# Without any policy everything gets through, so this only counts with the right policy in place.
check_sh "$CLIENT gets HTTP 200 from $API through $GP" '
  kubectl -n "$NS" get networkpolicy "$GP" &&
  [[ "$(http_code "$WEB_NS" "deploy/$CLIENT")" == 200 ]]
'
# curl prints 000 when it ran but could not connect (an exec failure prints nothing).
check_eq "Another Pod in $WEB_NS is blocked"                     000  http_code "$WEB_NS" netpol-probe
check_eq "An app=$CLIENT Pod in another namespace is blocked"  000  http_code "$PROBE_NS" netpol-probe

checks_done
