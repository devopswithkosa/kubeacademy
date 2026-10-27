#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

GW=gateway/shop-gateway
RT=httproute/shop-route

# protocol|port|hostname|tls mode|first certificateRef kind|name, one line per listener
LISTENERS=$(jp "$GW" "$NS" '{range .spec.listeners[*]}{.protocol}|{.port}|{.hostname}|{.tls.mode}|{.tls.certificateRefs[0].kind}|{.tls.certificateRefs[0].name}{"\n"}{end}')
MATCHES=$(jp "$RT" "$NS" '{range .spec.rules[*].matches[*]}{.path.type}|{.path.value}{"\n"}{end}')
BACKENDS=$(jp "$RT" "$NS" '{range .spec.rules[*].backendRefs[*]}{.name}|{.port}{"\n"}{end}')

check    "Gateway 'shop-gateway' exists in '$NS'"   kubectl -n "$NS" get "$GW"
check_eq "Gateway uses GatewayClass nginx-class"  nginx-class  jp "$GW" "$NS" '{.spec.gatewayClassName}'
check_sh "Gateway has an HTTPS listener on port 443"       'grep -q "^HTTPS|443|" <<<"$LISTENERS"'
check_sh "HTTPS listener hostname is $HOST" \
  'grep -qF "HTTPS|443|$HOST|" <<<"$LISTENERS"'
check_sh "HTTPS listener terminates TLS with Secret shop-tls" \
  'grep -Eq "^HTTPS\|443\|[^|]*\|(Terminate)?\|(Secret)?\|shop-tls$" <<<"$LISTENERS"'
check    "HTTPRoute 'shop-route' exists in '$NS'"   kubectl -n "$NS" get "$RT"
check_sh "HTTPRoute is attached to shop-gateway" '
  [[ " $(jp "$RT" "$NS" "{.spec.parentRefs[*].name}") " == *" shop-gateway "* ]]
'
check_sh "HTTPRoute hostname is $HOST" '
  [[ " $(jp "$RT" "$NS" "{.spec.hostnames[*]}") " == *" $HOST "* ]]
'
check_sh "HTTPRoute matches path $ING_PATH as PathPrefix"   'grep -qxF "PathPrefix|$ING_PATH" <<<"$MATCHES"'
check_sh "HTTPRoute sends traffic to shop-web:$SVC_PORT"   'grep -qxF "shop-web|$SVC_PORT" <<<"$BACKENDS"'

checks_done
