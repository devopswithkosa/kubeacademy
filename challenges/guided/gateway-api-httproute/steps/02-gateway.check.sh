#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=gw-lab
L='{.spec.listeners[?(@.name=="http")]'
check    "Gateway lab-gw exists"            kubectl -n "$NS" get gateway lab-gw
check_eq "gatewayClassName is lab-gc" lab-gc jp gateway/lab-gw "$NS" '{.spec.gatewayClassName}'
check_eq "Listener http on port 80"   80     jp gateway/lab-gw "$NS" "$L.port}"
check_eq "Listener protocol is HTTP"  HTTP   jp gateway/lab-gw "$NS" "$L.protocol}"
check_eq "Routes allowed from Same namespace" Same jp gateway/lab-gw "$NS" "$L.allowedRoutes.namespaces.from}"

checks_done
