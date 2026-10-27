#!/usr/bin/env bash
# Puts the original ~/.kube/config back if it still doesn't work.
export KUBECONFIG=/etc/kubernetes/admin.conf
source "${KA_LIB:?run via ./lab}/k8s.sh"

BACKUP="$KA_STATE/kubeconfig.orig"
[[ -e "$BACKUP" || -L "$BACKUP" ]] || exit 0          # setup never ran
KCFG=$(cat "$KA_STATE/kcfg-path" 2>/dev/null || echo "$HOME/.kube/config")

if ! command kubectl --kubeconfig "$KCFG" --request-timeout=10s get nodes >/dev/null 2>&1; then
  rm -f "$KCFG"
  cp -a "$BACKUP" "$KCFG"
  echo "restored original $KCFG"
fi
wait_api 60
