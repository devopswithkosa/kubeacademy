#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

PKI=/etc/kubernetes/pki
MANIFEST=/etc/kubernetes/manifests/kube-apiserver.yaml
as_root test -f "$PKI/apiserver.crt" || { echo "run this on the control plane node ($PKI/apiserver.crt not found)"; exit 1; }

# Pristine manifest for restore.sh (first run only).
[[ -f "$KA_STATE/kube-apiserver.yaml" ]] || as_root cp "$MANIFEST" "$KA_STATE/kube-apiserver.yaml"

# The certificate the candidate starts from: renewing it changes serial and expiry.
cert_field() { as_root openssl x509 -in "$1" -noout "-$2" | cut -d= -f2-; }
cert_field "$PKI/apiserver.crt" serial > "$KA_STATE/apiserver.serial"
date -d "$(cert_field "$PKI/apiserver.crt" enddate)" +%s > "$KA_STATE/apiserver.enddate"
cert_field "$PKI/apiserver-kubelet-client.crt" serial > "$KA_STATE/kubelet-client.serial" 2>/dev/null || true
date +%s > "$KA_STATE/setup-time"

as_root mkdir -p "$(dirname "$OUTFILE")"
as_root rm -f "$OUTFILE"
echo "apiserver certificate expires $(cert_field "$PKI/apiserver.crt" enddate)"
