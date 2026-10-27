#!/usr/bin/env bash
# Breaks root's ~/.kube/config: wrong API port + the wrong CA (front-proxy CA instead of the
# cluster CA). Our own kubectl calls always use the known-good admin.conf.
set -euo pipefail
export KUBECONFIG=/etc/kubernetes/admin.conf
source "${KA_LIB:?run via ./lab}/k8s.sh"

KCFG="$HOME/.kube/config"
BACKUP="$KA_STATE/kubeconfig.orig"
PKI=/etc/kubernetes/pki
[[ -f "$KUBECONFIG" ]] || { echo "run this on the control plane node ($KUBECONFIG not found)"; exit 1; }
[[ -e "$KCFG" ]]       || { echo "$KCFG not found"; exit 1; }
echo "$KCFG" > "$KA_STATE/kcfg-path"

uk() { command kubectl --kubeconfig "$KCFG" --request-timeout=8s "$@"; }

# Pristine copy (first run only; -a keeps a symlink a symlink) and fingerprints of the files
# the candidate must not touch.
if [[ ! -e "$BACKUP" && ! -L "$BACKUP" ]]; then
  uk get nodes >/dev/null 2>&1 || { echo "$KCFG doesn't work to begin with; not touching it"; exit 1; }
  cp -a "$KCFG" "$BACKUP"
  as_root sha256sum "$PKI/ca.crt" "$PKI/ca.key" "$PKI/apiserver.crt" > "$KA_STATE/pki.sha256"
  as_root sha256sum /etc/kubernetes/admin.conf > "$KA_STATE/admin.sha256"
fi

WRONG_CA=$(base64 -w0 "$PKI/front-proxy-ca.crt")
# Read through a possible symlink, then replace the link itself (never its target).
sed -E -e "s#^([[:space:]]*server: https://[^[:space:]]+):6443[[:space:]]*\$#\\1:$BAD_PORT#" \
       -e "s#^([[:space:]]*certificate-authority-data:).*#\\1 $WRONG_CA#" \
       < "$BACKUP" > "$KA_STATE/kubeconfig.broken"
if ! grep -q ":$BAD_PORT\$" "$KA_STATE/kubeconfig.broken"; then
  echo "server in $KCFG doesn't use port 6443; nothing changed"; exit 1
fi
rm -f "$KCFG"
install -m 600 "$KA_STATE/kubeconfig.broken" "$KCFG"

if uk get nodes >/dev/null 2>&1; then
  rm -f "$KCFG"; cp -a "$BACKUP" "$KCFG"
  echo "breaking $KCFG had no effect; restored it"; exit 1
fi
echo "$KCFG now points at the wrong port and the wrong CA"
