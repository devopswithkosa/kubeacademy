#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=kustomize-lab
check_sh "Deployment dev-web is gone" '! kubectl -n "$NS" get deploy dev-web >/dev/null 2>&1'
check_sh "Service dev-web is gone"    '! kubectl -n "$NS" get svc dev-web >/dev/null 2>&1'
check    "prod-web is still there"     kubectl -n "$NS" get deploy prod-web
check    "Service prod-web is still there" kubectl -n "$NS" get svc prod-web

checks_done
