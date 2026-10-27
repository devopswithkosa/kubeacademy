#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

S=svc/$SVC
ING=ingress/echo

NODE_IP=$(ka_node_ip "$(ka_worker)")
NODE_PORT=$(jp "$S" "$NS" "{.spec.ports[?(@.port==$SVC_PORT)].nodePort}")
# path|pathType|service|port number|port name for every path of every rule
PATHS=$(jp "$ING" "$NS" '{range .spec.rules[*].http.paths[*]}{.path}|{.pathType}|{.backend.service.name}|{.backend.service.port.number}|{.backend.service.port.name}{"\n"}{end}')

check    "Service '$SVC' exists in '$NS'"   kubectl -n "$NS" get "$S"
check_eq "Service type is NodePort"     NodePort  jp "$S" "$NS" '{.spec.type}'
check_sh "Service port is $SVC_PORT"         '[[ " $(jp "$S" "$NS" "{.spec.ports[*].port}") " == *" $SVC_PORT "* ]]'
check_eq "Service targetPort is 8080"   8080      jp "$S" "$NS" "{.spec.ports[?(@.port==$SVC_PORT)].targetPort}"
check_sh "Service has endpoints" '
  [[ -n "$(kubectl -n "$NS" get endpointslices -l kubernetes.io/service-name=$SVC \
      -o jsonpath="{.items[*].endpoints[*].addresses[0]}")" ]]
'
check    "Ingress 'echo' exists in '$NS'"     kubectl -n "$NS" get "$ING"
check_sh "Ingress host is $ING_HOST" '
  [[ " $(jp "$ING" "$NS" "{.spec.rules[*].host}") " == *" $ING_HOST "* ]]
'
check_sh "Ingress routes $ING_PATH (Prefix) to $SVC:$SVC_PORT" '
  grep -Eq "^$ING_PATH\|Prefix\|$SVC\|($SVC_PORT\||\|.+)" <<<"$PATHS"
'
check_eq "curl $NODE_IP:${NODE_PORT:-<nodePort>}$ING_PATH returns 200"  200 \
  curl -s -o /dev/null -w '%{http_code}' --max-time 5 "http://$NODE_IP:$NODE_PORT$ING_PATH"

checks_done
