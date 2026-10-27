#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose SITE      shop portal news
derive FRONT_NS  "$SITE-web"
derive BACK_NS   "$SITE-api"
derive FRONTEND  "$SITE-frontend"
derive BACKEND   "$SITE-backend"
choose POLICY    allow-frontend backend-ingress
# What is wrong in the policy: the allowed Pod label, or the allowed port.
choose BREAK     label port
