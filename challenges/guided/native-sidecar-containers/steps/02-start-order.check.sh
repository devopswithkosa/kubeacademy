#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=sidecar-lab
check_sh "The log-shipper sidecar received nginx access-log lines" '
  kubectl -n "$NS" logs deploy/web -c log-shipper --tail=200 | grep -q "GET /"
'

checks_done
