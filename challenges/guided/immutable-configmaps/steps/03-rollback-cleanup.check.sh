#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=immutable-lab
# Name of the current (Running, not terminating) app Pod.
live_pod() {
  kubectl -n "$NS" get pods -l app=app --no-headers \
    -o custom-columns=N:.metadata.name,D:.metadata.deletionTimestamp,P:.status.phase |
    awk '$2=="<none>" && $3=="Running" {print $1; exit}'
}
in_pod() { kubectl -n "$NS" exec "$(live_pod)" -c app -- "$@"; }
# ConfigMap names referenced by the Pod template (envFrom, env, volumes).
cm_refs() {
  jp deploy/app "$NS" '{.spec.template.spec.containers[*].envFrom[*].configMapRef.name} {.spec.template.spec.containers[*].env[*].valueFrom.configMapKeyRef.name} {.spec.template.spec.volumes[*].configMap.name}' |
    tr ' ' '\n' | grep . | sort -u
}
check_eq "The Deployment references app-config-v1 again" app-config-v1 cm_refs
check    "Rollout finished"                        wait_deploy "$NS" app 90s
check_eq "LOG_LEVEL=info inside the container" info in_pod printenv LOG_LEVEL
check_sh "The mutable app-config is deleted" '! kubectl -n "$NS" get configmap app-config >/dev/null 2>&1'
check    "app-config-v1 still exists"          kubectl -n "$NS" get configmap app-config-v1

checks_done
