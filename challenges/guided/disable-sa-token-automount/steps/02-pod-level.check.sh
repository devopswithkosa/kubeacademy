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

check_eq "metrics-agent Pod spec sets automountServiceAccountToken: false" false \
  jp deploy/metrics-agent "$NS" '{.spec.template.spec.automountServiceAccountToken}'
check    "metrics-agent rollout finished" wait_deploy "$NS" metrics-agent 90s
check_eq "metrics-agent Pods have no API token volume" absent token_state metrics-agent
check_eq "No token file inside the metrics-agent container" absent in_pod metrics-agent

checks_done
