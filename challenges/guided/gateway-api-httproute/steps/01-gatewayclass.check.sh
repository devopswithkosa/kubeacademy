#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

check    "GatewayClass lab-gc exists"  kubectl get gatewayclass lab-gc
check_eq "controllerName is example.com/gateway-controller" example.com/gateway-controller \
  jp gatewayclass/lab-gc "" '{.spec.controllerName}'

checks_done
