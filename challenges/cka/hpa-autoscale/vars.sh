#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS       traffic storefront-prod promo-traffic
choose APP      storefront-web checkout-web catalog-web
derive HPA      "${APP%-web}-hpa"
choose CPU_PCT  50 60 70 80
number MIN_REPLICAS 1 2
number MAX_REPLICAS 4 6
choose WINDOW   30 60 90 120
