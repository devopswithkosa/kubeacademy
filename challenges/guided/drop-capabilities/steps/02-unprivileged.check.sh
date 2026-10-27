#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=caps-lab
SC='{.spec.template.spec.containers[0].securityContext'
check_eq    "web uses nginxinc/nginx-unprivileged:1.27-alpine" nginxinc/nginx-unprivileged:1.27-alpine \
  jp deploy/web "$NS" '{.spec.template.spec.containers[0].image}'
check_match "web still drops ALL" '(^| )(ALL|all)( |$)' jp deploy/web "$NS" "$SC.capabilities.drop[*]}"
check_eq    "allowPrivilegeEscalation is still false" false jp deploy/web "$NS" "$SC.allowPrivilegeEscalation}"
check       "Rollout finished" wait_deploy "$NS" web 90s
check_match "Bounding set is empty (CapBnd 0000000000000000)" '0000000000000000' \
  kubectl -n "$NS" exec deploy/web -- grep CapBnd /proc/1/status
check       "nginx answers on port 8080" kubectl -n "$NS" exec deploy/web -- wget -qO- http://localhost:8080

checks_done
