#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose CHART    webapp storefront catalog
choose RELEASE  shop-frontend team-site promo-web
choose NS       helm-apps web-prod marketing
number REPLICAS 2 3
choose NEW_TAG  1.26-alpine 1.25-alpine
fixed  OLD_TAG  1.27-alpine
