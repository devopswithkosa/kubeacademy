#!/usr/bin/env bash
# Namespaces, app names and which file (a/b/c) holds the least permissive policy vary.
source "${KA_LIB:?run via ./lab}/vars.sh"

choose WEB_NS  web-tier frontend-tier portal-tier
choose DATA_NS data-tier backend-tier records-tier
choose CLIENT  web-client portal-client
choose API     data-api records-api
# GOOD = namespace AND pod selector on TCP 80 (the answer), OPEN = allow-all, WIDE = namespace OR ipBlock
choose LAYOUT  1 2 3
case "$LAYOUT" in
  1) good=c open=a wide=b ;;
  2) good=a open=b wide=c ;;
  3) good=b open=c wide=a ;;
esac
derive GOOD "$good"
derive OPEN "$open"
derive WIDE "$wide"
