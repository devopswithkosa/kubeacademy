#!/usr/bin/env bash
# The 3 replicas and the 10-33% band stay fixed; names vary.
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS     shop web-store outlet
choose DEPLOY storefront webshop catalog-ui
