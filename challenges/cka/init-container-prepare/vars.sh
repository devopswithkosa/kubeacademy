#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS        landing-pages docs-site promo-site
choose APP       landing-page docs-portal promo-web
choose INIT_NAME prepare-content fetch-content
choose CONTENT   "Welcome to the summer sale" "Docs build 2026.10" "Service is up and running"
fixed  WEB_ROOT  /usr/share/nginx/html
