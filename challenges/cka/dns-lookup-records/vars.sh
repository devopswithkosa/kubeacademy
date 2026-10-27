#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS       name-lookup resolver-test dns-check
choose SVC      backend-svc catalog-svc
choose POD      web-backend api-backend
choose OUT_DIR  /opt/dns-records /srv/dns-records
derive SVC_FILE "$OUT_DIR/service-lookup.txt"
derive POD_FILE "$OUT_DIR/pod-lookup.txt"
