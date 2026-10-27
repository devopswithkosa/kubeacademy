#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=nonroot-lab
S='{.spec.template.spec'
check_eq    "Image is nginxinc/nginx-unprivileged:1.27-alpine" nginxinc/nginx-unprivileged:1.27-alpine \
  jp deploy/web "$NS" "$S.containers[0].image}"
check_match "runAsNonRoot is still true" 'true' \
  jp deploy/web "$NS" "$S.securityContext.runAsNonRoot}$S.containers[0].securityContext.runAsNonRoot}"
check_match "runAsUser is set to a non-zero UID" '^[1-9][0-9]*$' \
  jp deploy/web "$NS" "$S.containers[0].securityContext.runAsUser}$S.securityContext.runAsUser}"
check       "Rollout finished" wait_deploy "$NS" web 90s
check_sh    "nginx runs as a non-root UID" '
  uid=$(kubectl -n "$NS" exec deploy/web -- id -u); [[ -n "$uid" && "$uid" != 0 ]]
'
check       "nginx answers on port 8080" kubectl -n "$NS" exec deploy/web -- wget -qO- http://localhost:8080

checks_done
