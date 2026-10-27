#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=caps-lab
SC='{.spec.template.spec.containers[0].securityContext'
check_match "web drops ALL capabilities" '(^| )(ALL|all)( |$)' jp deploy/web "$NS" "$SC.capabilities.drop[*]}"
check_eq    "web sets allowPrivilegeEscalation: false" false jp deploy/web "$NS" "$SC.allowPrivilegeEscalation}"

checks_done
