#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

cd "$HOME"
openssl genrsa -out "$KUSER.key" 2048 2>/dev/null
openssl req -new -key "$KUSER.key" -subj "/CN=$KUSER" -out "$KUSER.csr"

kubectl apply -f - <<YAML
apiVersion: certificates.k8s.io/v1
kind: CertificateSigningRequest
metadata:
  name: $KUSER
spec:
  request: $(base64 < "$KUSER.csr" | tr -d '\n')
  signerName: kubernetes.io/kube-apiserver-client
  expirationSeconds: 86400
  usages:
  - client auth
YAML
kubectl certificate approve "$KUSER"
for _ in $(seq 1 30); do
  [[ -n "$(kubectl get csr "$KUSER" -o jsonpath='{.status.certificate}')" ]] && break
  sleep 2
done
kubectl get csr "$KUSER" -o jsonpath='{.status.certificate}' | base64 -d > "$KUSER.crt"

SERVER=$(kubectl config view --minify -o jsonpath='{.clusters[0].cluster.server}')
CA=/etc/kubernetes/pki/ca.crt
if [[ ! -r "$CA" ]]; then
  kubectl config view --minify --raw -o jsonpath='{.clusters[0].cluster.certificate-authority-data}' |
    base64 -d > "$KA_STATE/ca.crt"
  CA="$KA_STATE/ca.crt"
fi
kubectl config set-cluster kubernetes --server="$SERVER" --certificate-authority="$CA" \
  --embed-certs=true --kubeconfig="$KUBECONFIG_FILE" >/dev/null
kubectl config set-credentials "$KUSER" --client-key="$KUSER.key" --client-certificate="$KUSER.crt" \
  --embed-certs=true --kubeconfig="$KUBECONFIG_FILE" >/dev/null
kubectl config set-context "$KUSER" --cluster=kubernetes --user="$KUSER" --namespace="$NS" \
  --kubeconfig="$KUBECONFIG_FILE" >/dev/null
kubectl config use-context "$KUSER" --kubeconfig="$KUBECONFIG_FILE" >/dev/null

kubectl -n "$NS" create role "$ROLE" --verb=get,list --resource=pods
kubectl -n "$NS" create rolebinding "$ROLE-$KUSER" --role="$ROLE" --user="$KUSER"
