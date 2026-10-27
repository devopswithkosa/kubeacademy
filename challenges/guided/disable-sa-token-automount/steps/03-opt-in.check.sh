#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=automount-lab
# Prints "mounted" or "absent" for the live (non-terminating) Pods of an app, judged by the
# kube-api-access-* projected volume that the ServiceAccount admission plugin injects.
token_state() {
  local lines
  lines=$(kubectl -n "$NS" get pods -l "app=$1" \
    -o jsonpath="{range .items[*]}{.metadata.deletionTimestamp}{\"|\"}{.spec.volumes[*].name}{\"\n\"}{end}" | grep "^|")
  [[ -z "$lines" ]] && { echo none; return; }
  if grep -q "kube-api-access" <<< "$lines"; then echo mounted; else echo absent; fi
}
in_pod() {
  kubectl -n "$NS" exec "deploy/$1" -- sh -c "[ -e /var/run/secrets/kubernetes.io/serviceaccount/token ] && echo mounted || echo absent"
}

check_eq "SA web still has automountServiceAccountToken: false" false jp serviceaccount/web "$NS" '{.automountServiceAccountToken}'
check_eq "api-client Pod spec opts in (automountServiceAccountToken: true)" true \
  jp deploy/api-client "$NS" '{.spec.template.spec.automountServiceAccountToken}'
check    "api-client rollout finished" wait_deploy "$NS" api-client 90s
check_eq "api-client has its token mounted" mounted in_pod api-client
check_eq "web still has no token" absent in_pod web

checks_done
