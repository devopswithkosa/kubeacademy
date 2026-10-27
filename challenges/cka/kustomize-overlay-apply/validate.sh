#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

OVERLAY="$HOME/kustomize/$APP/overlays/prod"
BASE="$HOME/kustomize/$APP/base"
DEP="deploy/prod-$APP"
SVC="svc/prod-$APP"

overlay_file() {
  local f
  for f in kustomization.yaml kustomization.yml Kustomization; do
    [[ -f "$OVERLAY/$f" ]] && { echo "$OVERLAY/$f"; return 0; }
  done
  return 1
}
uses_base() {
  local f
  f=$(overlay_file) || return 1
  grep -Eq "^[[:space:]]*-[[:space:]]*[\"']?\.\./\.\./base/?[\"']?[[:space:]]*$" "$f" ||
    grep -Eq "^[[:space:]]*-[[:space:]]*[\"']?$BASE/?[\"']?[[:space:]]*$" "$f"
}
renders() {
  local out
  out=$(kubectl kustomize "$OVERLAY" 2>/dev/null) || return 1
  grep -q "name: prod-$APP" <<< "$out" &&
  grep -q "image: nginx:$TAG" <<< "$out" &&
  grep -Eq "replicas: $REPLICAS\$" <<< "$out" &&
  grep -Eq "env: \"?prod\"?\$" <<< "$out"
}
pods_ready() {
  local i
  for i in $(seq 1 12); do
    [[ "$(jp "$DEP" "$NS" '{.status.readyReplicas}')" == "$REPLICAS" &&
       "$(jp "$DEP" "$NS" '{.status.updatedReplicas}')" == "$REPLICAS" ]] && return 0
    sleep 5
  done
  return 1
}

check    "Overlay kustomization exists in overlays/prod and uses ../../base" uses_base
check    "Overlay builds (kubectl kustomize) with prefix, replicas, tag and label" renders
check    "Deployment prod-$APP exists in '$NS'"         kubectl -n "$NS" get "$DEP"
check_eq "Deployment has $REPLICAS replicas"            "$REPLICAS"        jp "$DEP" "$NS" '{.spec.replicas}'
check_eq "Deployment uses nginx:$TAG"                   "nginx:$TAG"       jp "$DEP" "$NS" '{.spec.template.spec.containers[0].image}'
check_sh "Deployment and its Pods carry env=prod" '
  [[ "$(jp "$DEP" "$NS" "{.metadata.labels.env}")" == prod &&
     "$(jp "$DEP" "$NS" "{.spec.template.metadata.labels.env}")" == prod ]]
'
check_eq "Service prod-$APP in '$NS' carries env=prod"  prod               jp "$SVC" "$NS" '{.metadata.labels.env}'
check    "All $REPLICAS Pods are Ready"                 pods_ready

guard_sh "Base files unchanged" '( cd "$BASE" && sha256sum --quiet -c "$KA_STATE/base.sha256" )'

checks_done
