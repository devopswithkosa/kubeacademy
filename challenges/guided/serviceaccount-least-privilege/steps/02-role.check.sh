#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=rbac-lab
SA=system:serviceaccount:$NS:reporter
can() { kubectl -n "$NS" auth can-i "$@" --as="$SA" 2>/dev/null; }
check_eq "reporter can get configmaps"        yes can get configmaps
check_eq "reporter can list configmaps"       yes can list configmaps
check_eq "reporter can watch configmaps"      yes can watch configmaps
check_eq "reporter cannot delete configmaps"  no  can delete configmaps
check_eq "reporter cannot read secrets"       no  can get secrets
check_eq "reporter cannot list pods"          no  can list pods
check_eq "reporter has no rights in other namespaces" no \
  kubectl -n default auth can-i get configmaps --as="$SA"

checks_done
