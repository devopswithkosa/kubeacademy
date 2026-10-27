#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

SVC_IP=$(jp svc/secure-site "$NS" '{.spec.clusterIP}')
# Active ssl_protocols lines from the ConfigMap (comments stripped).
PROTOS=$(jp cm/secure-site-nginx "$NS" '{.data.nginx\.conf}' | sed 's/#.*//' | grep -E '^[[:space:]]*ssl_protocols[[:space:]]')

tls() { curl -sk --max-time 5 --resolve "$HOST:443:$SVC_IP" "$@" "https://$HOST/" >/dev/null 2>&1; }
TLS13=fail; tls --tlsv1.3 && TLS13=ok
TLS12=open; tls --tls-max 1.2 || TLS12=refused

check_sh "ConfigMap ssl_protocols is TLSv1.3 only" '
  [[ -n "$PROTOS" ]] && grep -Eq "^[[:space:]]*ssl_protocols[[:space:]]+TLSv1\.3[[:space:]]*;" <<<"$PROTOS" &&
  ! grep -Eq "TLSv1(\.[012])?([[:space:];]|$)" <<<"$PROTOS"
'
guard    "Deployment secure-site is rolled out"   wait_deploy "$NS" secure-site 60s
check_sh "/etc/hosts maps $HOST to the Service ClusterIP" '
  [[ -n "$SVC_IP" ]] &&
  awk -v ip="$SVC_IP" -v host="$HOST" "\$1 == ip { for (i = 2; i <= NF; i++) if (\$i == host) found = 1 } END { exit !found }" /etc/hosts
'
# TLS 1.3 already works at the start: it's a "don't break it" guard. Rejecting 1.2 is the
# evidence that the running Pods picked up the new config.
guard_sh "TLS 1.3 connection succeeds"                     '[[ "$TLS13" == ok ]]'
check_sh "TLS 1.2 (and older) connection is rejected"     '[[ "$TLS13" == ok && "$TLS12" == refused ]]'

checks_done
