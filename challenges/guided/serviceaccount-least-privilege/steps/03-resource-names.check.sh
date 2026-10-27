#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=rbac-lab
SA=system:serviceaccount:$NS:reporter
check_eq "reporter can get configmap app-config"    yes kubectl -n "$NS" auth can-i get configmaps/app-config --as="$SA"
check_eq "reporter cannot get configmap db-config"  no  kubectl -n "$NS" auth can-i get configmaps/db-config --as="$SA"
check_eq "reporter cannot delete app-config"        no  kubectl -n "$NS" auth can-i delete configmaps/app-config --as="$SA"
api() {
  kubectl -n "$NS" exec deploy/reporter -- sh -c '
    T=/var/run/secrets/kubernetes.io/serviceaccount
    curl -s -o /dev/null -w "%{http_code}" --cacert $T/ca.crt -H "Authorization: Bearer $(cat $T/token)" \
      https://kubernetes.default.svc/api/v1/namespaces/'"$NS"'/configmaps/'"$1"
}
check_eq "From the Pod: app-config is readable (200)" 200 api app-config
check_eq "From the Pod: db-config is forbidden (403)" 403 api db-config

checks_done
