#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=helm-lab
check_sh "Release web is no longer installed" '! helm -n "$NS" list -q | grep -qx web'
check_sh "Deployment web is gone" '! kubectl -n "$NS" get deploy web >/dev/null 2>&1'
check_sh "Service web is gone"    '! kubectl -n "$NS" get svc web >/dev/null 2>&1'

checks_done
