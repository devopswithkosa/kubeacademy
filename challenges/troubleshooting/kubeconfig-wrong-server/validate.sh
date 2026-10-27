#!/usr/bin/env bash
# Our own API checks use the known-good admin kubeconfig; ~/.kube/config is tested separately.
export KUBECONFIG=/etc/kubernetes/admin.conf
source "${KA_LIB:?run via ./lab}/checks.sh"

KCFG=$(cat "$KA_STATE/kcfg-path" 2>/dev/null || echo "$HOME/.kube/config")
CA=/etc/kubernetes/pki/ca.crt

uk() { command kubectl --kubeconfig "$KCFG" --request-timeout=10s "$@"; }
view() { uk config view --raw --minify -o jsonpath="$1" 2>/dev/null; }

fingerprint() {  # fingerprint <pem file>; falls back to the raw bytes without openssl
  if command -v openssl >/dev/null 2>&1; then openssl x509 -noout -fingerprint -sha256 -in "$1" 2>/dev/null
  else cat "$1"; fi
}

ca_matches() {
  local data file tmp
  data=$(view '{.clusters[0].cluster.certificate-authority-data}')
  file=$(view '{.clusters[0].cluster.certificate-authority}')
  if [[ -n "$data" ]]; then
    tmp=$(mktemp); base64 -d <<<"$data" > "$tmp" 2>/dev/null
    file="$tmp"
  elif [[ -n "$file" && "$file" != /* ]]; then
    file="$(dirname "$KCFG")/$file"
  fi
  [[ -n "$file" && -s "$file" ]] || return 1
  local a b; a=$(fingerprint "$file"); b=$(fingerprint "$CA")
  [[ -n "$tmp" ]] && rm -f "$tmp"
  [[ -n "$a" && "$a" == "$b" ]]
}

API_PORT=$(command kubectl config view --minify -o jsonpath='{.clusters[0].cluster.server}' 2>/dev/null | sed -E 's#.*:([0-9]+)/?$#\1#')

check    "kubectl get nodes works with $KCFG"                       uk get nodes
check_sh "$KCFG points at the API server port ${API_PORT:-6443}" '
  [[ "$(view "{.clusters[0].cluster.server}")" =~ :${API_PORT:-6443}/?$ ]]
'
check    "$KCFG trusts the cluster CA ($CA)"                        ca_matches
check_eq "$KCFG still has full admin rights"            yes         uk auth can-i "*" "*" --all-namespaces
guard_sh "TLS verification is not disabled in $KCFG" '
  [[ "$(view "{.clusters[0].cluster.insecure-skip-tls-verify}")" != true ]]
'
guard    "Cluster certificates were not regenerated"   as_root sha256sum --quiet -c "$KA_STATE/pki.sha256"
guard    "/etc/kubernetes/admin.conf was not modified"  as_root sha256sum --quiet -c "$KA_STATE/admin.sha256"

checks_done
