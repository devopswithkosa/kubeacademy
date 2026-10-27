#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

URL="http://$BACKEND.$BACK_NS"
PROBE_NS="netpol-probe-$$"

http_code() {  # http_code <namespace> <pod|deploy/x>; curl prints 000 when it can't connect
  kubectl -n "$1" exec "$2" -- curl -s -o /dev/null -w '%{http_code}' --max-time 4 "$URL" 2>/dev/null
}
reaches() {  # a few tries: policy changes take a moment to be enforced
  local i
  for i in 1 2 3; do [[ "$(http_code "$FRONT_NS" "deploy/$FRONTEND")" == 200 ]] && return 0; sleep 3; done
  return 1
}

# Two temporary clients that must stay blocked:
#  - another Pod in the frontend namespace (without the frontend label)
#  - a Pod with the frontend label, but in another namespace
cleanup_probe() {
  command kubectl delete ns "$PROBE_NS" --ignore-not-found --wait=false >/dev/null 2>&1
  command kubectl -n "$FRONT_NS" delete pod netpol-probe --ignore-not-found --wait=false >/dev/null 2>&1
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
  labels: {app: $FRONTEND}
spec:
  terminationGracePeriodSeconds: 1
  containers:
  - name: curl
    image: curlimages/curl:8.10.1
    command: ["sh", "-c", "sleep 300"]
---
apiVersion: v1
kind: Pod
metadata:
  name: netpol-probe
  namespace: $FRONT_NS
  labels: {app: netpol-probe}
spec:
  terminationGracePeriodSeconds: 1
  containers:
  - name: curl
    image: curlimages/curl:8.10.1
    command: ["sh", "-c", "sleep 300"]
YAML
command kubectl -n "$PROBE_NS" wait --for=condition=Ready pod/netpol-probe --timeout=60s >/dev/null 2>&1
command kubectl -n "$FRONT_NS" wait --for=condition=Ready pod/netpol-probe --timeout=60s >/dev/null 2>&1

check    "$FRONTEND gets HTTP 200 from $URL"   reaches
guard    "NetworkPolicy $POLICY still exists in $BACK_NS"   kubectl -n "$BACK_NS" get networkpolicy "$POLICY"
guard_eq "No other NetworkPolicy was added in $BACK_NS"     1 \
  bash -c "kubectl -n '$BACK_NS' get networkpolicy --no-headers 2>/dev/null | grep -c ."
guard_eq "$POLICY still protects the app=$BACKEND Pods"     "$BACKEND" \
  jp "networkpolicy/$POLICY" "$BACK_NS" '{.spec.podSelector.matchLabels.app}'
guard_eq "$POLICY only opens TCP port 80"                   80 \
  jp "networkpolicy/$POLICY" "$BACK_NS" '{.spec.ingress[*].ports[*].port}'
guard_eq "$FRONTEND Pods keep their label app=$FRONTEND"    "$FRONTEND" \
  jp "deploy/$FRONTEND" "$FRONT_NS" '{.spec.template.metadata.labels.app}'
guard_eq "Another Pod in $FRONT_NS is still blocked"        000  http_code "$FRONT_NS" netpol-probe
guard_eq "An app=$FRONTEND Pod in another namespace is still blocked"  000  http_code "$PROBE_NS" netpol-probe

checks_done
