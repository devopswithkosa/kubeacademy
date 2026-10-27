#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

MANIFEST=/etc/kubernetes/manifests/kube-apiserver.yaml

as_root mkdir -p "$(dirname "$OUTFILE")"
as_root kubeadm certs check-expiration | grep '^apiserver ' | as_root tee "$OUTFILE" >/dev/null
as_root kubeadm certs renew apiserver

# Restart the static Pod: out of the folder, wait until it's gone, back in.
as_root mv "$MANIFEST" /etc/kubernetes/kube-apiserver.yaml
for _ in $(seq 1 30); do
  as_root crictl ps -q --name kube-apiserver 2>/dev/null | grep -q . || break
  sleep 3
done
as_root mv /etc/kubernetes/kube-apiserver.yaml "$MANIFEST"
sleep 10
wait_api 240

want=$(as_root openssl x509 -in /etc/kubernetes/pki/apiserver.crt -noout -serial | cut -d= -f2-)
for _ in $(seq 1 24); do
  got=$(echo | timeout 10 openssl s_client -connect 127.0.0.1:6443 2>/dev/null |
    openssl x509 -noout -serial 2>/dev/null | cut -d= -f2-)
  [[ "$got" == "$want" ]] && break
  sleep 5
done
