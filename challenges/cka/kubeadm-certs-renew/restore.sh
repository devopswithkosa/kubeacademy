#!/usr/bin/env bash
# Puts the kube-apiserver manifest back if it was moved away (restart) and never returned.
source "${KA_LIB:?run via ./lab}/k8s.sh"

MANIFEST=/etc/kubernetes/manifests/kube-apiserver.yaml
BACKUP="$KA_STATE/kube-apiserver.yaml"

if [[ -f "$BACKUP" ]] && ! as_root test -f "$MANIFEST"; then
  as_root cp "$BACKUP" "$MANIFEST"
  echo "put kube-apiserver.yaml back into /etc/kubernetes/manifests"
elif [[ -f "$BACKUP" ]] && ! wait_api 60 && ! as_root cmp -s "$BACKUP" "$MANIFEST"; then
  as_root cp "$BACKUP" "$MANIFEST"
  echo "restored the original kube-apiserver manifest"
fi
wait_api 240
