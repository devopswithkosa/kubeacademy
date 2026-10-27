#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

SVC_IP=$(jp "svc/$SVC" "$NS" '{.spec.clusterIP}')
POD_IP=$(jp "pod/$POD" "$NS" '{.status.podIP}')
DASHED="${POD_IP//./-}"

# has_ip <file> <ip>: the IP appears as a whole address (not as part of 10.96.0.10 or ip:53)
has_ip() {
  [[ -n "$2" ]] && grep -Eq "(^|[^0-9.])${2//./\\.}([^0-9.:#]|\$)" "$1"
}

check_sh "$SVC_FILE: nslookup of $SVC.$NS.svc.<domain> answering $SVC_IP" '
  f="$SVC_FILE"
  [[ -s "$f" ]] && grep -q "Name:" "$f" && grep -q "$SVC\.$NS\.svc\." "$f" && has_ip "$f" "$SVC_IP"
'
check_sh "$POD_FILE: nslookup of $DASHED.$NS.pod.<domain> answering $POD_IP" '
  f="$POD_FILE"
  [[ -s "$f" && -n "$POD_IP" ]] && grep -q "Name:" "$f" && grep -q "$DASHED\.$NS\.pod\." "$f" && has_ip "$f" "$POD_IP"
'
guard_eq "Pod $POD still Running"  Running  jp "pod/$POD" "$NS" '{.status.phase}'
guard    "Service $SVC still exists"        kubectl -n "$NS" get "svc/$SVC"

checks_done
