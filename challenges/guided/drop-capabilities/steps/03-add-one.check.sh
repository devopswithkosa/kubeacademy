#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=caps-lab
SC='{.spec.template.spec.containers[0].securityContext'
check_match "legacy drops ALL" '(^| )(ALL|all)( |$)' jp deploy/legacy "$NS" "$SC.capabilities.drop[*]}"
check_match "legacy adds back NET_BIND_SERVICE" '^(CAP_)?NET_BIND_SERVICE$' \
  jp deploy/legacy "$NS" "$SC.capabilities.add[*]}"
check_eq    "legacy sets allowPrivilegeEscalation: false" false jp deploy/legacy "$NS" "$SC.allowPrivilegeEscalation}"
check       "Rollout finished" wait_deploy "$NS" legacy 90s
check_match "Only CAP_NET_BIND_SERVICE is left (CapBnd 0000000000000400)" '0000000000000400' \
  kubectl -n "$NS" exec deploy/legacy -- grep CapBnd /proc/1/status
check_eq    "legacy still serves on port 80" "legacy ok" \
  kubectl -n "$NS" exec deploy/legacy -- wget -qO- http://localhost:80

checks_done
