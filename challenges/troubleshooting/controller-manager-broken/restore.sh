#!/usr/bin/env bash
# Puts the original kube-controller-manager manifest back if it is still broken.
source "${KA_LIB:?run via ./lab}/k8s.sh"

MANIFEST=/etc/kubernetes/manifests/kube-controller-manager.yaml
BACKUP="$KA_STATE/kube-controller-manager.yaml"
[[ -f "$BACKUP" ]] || exit 0          # setup never ran

healthz() { curl -sk --max-time 3 https://127.0.0.1:10257/healthz 2>/dev/null | grep -qx ok; }

broken() {
  grep -Eq 'controller-manager\.cfg|kube-controller-manger' "$MANIFEST" 2>/dev/null && return 0
  local i
  for i in $(seq 1 6); do healthz && return 1; sleep 5; done   # grace for a fresh fix
  return 0
}

if ! as_root cmp -s "$BACKUP" "$MANIFEST" && broken; then
  as_root cp "$BACKUP" "$MANIFEST"
  echo "restored original kube-controller-manager manifest"
fi
for _ in $(seq 1 36); do healthz && break; sleep 5; done
wait_api 120
