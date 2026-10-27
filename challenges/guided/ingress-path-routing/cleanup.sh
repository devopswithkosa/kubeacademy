#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

INGRESS_NGINX_URL=https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.11.3/deploy/static/provider/baremetal/deploy.yaml

kubectl delete namespace ingress-lab --ignore-not-found --wait=false

# Remove the controller only if this lab installed it.
if [[ -f "$KA_STATE/installed-ingress-nginx" ]]; then
  # The admission webhook goes first so Ingress operations never hang on a missing endpoint.
  kubectl delete validatingwebhookconfiguration ingress-nginx-admission --ignore-not-found >/dev/null 2>&1 || true
  kubectl delete -f "$INGRESS_NGINX_URL" --ignore-not-found --wait=false >/dev/null 2>&1 || true
  # Fallback in case the manifest could not be downloaded.
  kubectl delete namespace ingress-nginx --ignore-not-found --wait=false >/dev/null 2>&1 || true
  kubectl delete ingressclass nginx --ignore-not-found >/dev/null 2>&1 || true
  kubectl delete clusterrolebinding ingress-nginx ingress-nginx-admission --ignore-not-found >/dev/null 2>&1 || true
  kubectl delete clusterrole ingress-nginx ingress-nginx-admission --ignore-not-found >/dev/null 2>&1 || true
  rm -f "$KA_STATE/installed-ingress-nginx"
fi
exit 0
