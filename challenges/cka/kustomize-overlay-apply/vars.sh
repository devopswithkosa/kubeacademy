#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose APP      checkout inventory notifier
choose NS       shop-prod retail-prod store-prod
number REPLICAS 3 4
choose TAG      1.26-alpine 1.25-alpine
fixed  BASE_TAG 1.27-alpine
