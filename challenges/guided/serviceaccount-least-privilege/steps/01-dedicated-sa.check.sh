#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=rbac-lab
check_sh "ClusterRoleBinding rbac-lab-reporter-admin is gone" '! kubectl get clusterrolebinding rbac-lab-reporter-admin'
check_eq "default SA is no longer cluster-admin" no \
  kubectl auth can-i '*' '*' --as=system:serviceaccount:$NS:default
check    "ServiceAccount reporter exists" kubectl -n "$NS" get serviceaccount reporter
check_eq "reporter Deployment uses SA reporter" reporter \
  jp deploy/reporter "$NS" '{.spec.template.spec.serviceAccountName}'
check    "Rollout finished" wait_deploy "$NS" reporter 90s

checks_done
