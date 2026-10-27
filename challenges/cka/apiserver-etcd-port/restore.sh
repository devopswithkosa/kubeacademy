#!/usr/bin/env bash
# Puts the original manifest back if the API server is still broken.
source "${KA_LIB:?run via ./lab}/k8s.sh"

MANIFEST=/etc/kubernetes/manifests/kube-apiserver.yaml
BACKUP="$KA_STATE/kube-apiserver.yaml"

if [[ -f "$BACKUP" ]] && ! as_root cmp -s "$BACKUP" "$MANIFEST"; then
  if grep -E -- "--etcd-servers=" "$MANIFEST" | grep -q ":2380" || ! api_up; then
    as_root cp "$BACKUP" "$MANIFEST"
    echo "restored original kube-apiserver manifest"
  fi
fi
wait_api 240
