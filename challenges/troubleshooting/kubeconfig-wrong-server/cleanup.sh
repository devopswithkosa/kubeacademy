#!/usr/bin/env bash
export KUBECONFIG=/etc/kubernetes/admin.conf
source "${KA_LIB:?run via ./lab}/k8s.sh"

BACKUP="$KA_STATE/kubeconfig.orig"
KCFG=$(cat "$KA_STATE/kcfg-path" 2>/dev/null || echo "$HOME/.kube/config")
# Always put the exact original back (file or symlink), whatever the candidate did.
if [[ -e "$BACKUP" || -L "$BACKUP" ]]; then
  rm -f "$KCFG"
  cp -a "$BACKUP" "$KCFG"
fi
rm -f "$BACKUP" "$KA_STATE/kubeconfig.broken" "$KA_STATE/kcfg-path" "$KA_STATE/pki.sha256" "$KA_STATE/admin.sha256"
true
