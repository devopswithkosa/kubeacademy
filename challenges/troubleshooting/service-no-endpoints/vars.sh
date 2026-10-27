#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

# Namespace, the app (Deployment, Service and Pod label) and the wrong selector value.
choose VARIANT 1 2 3
case "$VARIANT" in
  1) derive NS checkout;   derive APP checkout-api;   derive BAD_APP checkout ;;
  2) derive NS cart;       derive APP cart-service;   derive BAD_APP cart-svc ;;
  3) derive NS storefront; derive APP storefront-web; derive BAD_APP storefront ;;
esac
choose TIER     backend api web
choose BAD_PORT 8080 8000 3000
