#!/usr/bin/env bash
# Gateway API version, GatewayClass and object names stay fixed; what the Ingress routes varies.
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS       web-shop shop-frontend retail-web
choose HOST     gateway.shop.k8s.local shop.example.internal store.k8s.local
choose SVC_PORT 80 8080
choose ING_PATH / /shop /store
choose GWCLASS  edge-gateways public-gateways shop-gateways
