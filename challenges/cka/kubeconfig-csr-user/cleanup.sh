#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl delete csr "$KUSER" --ignore-not-found >/dev/null 2>&1
# A ClusterRoleBinding for the user made by mistake would outlive the namespace.
for crb in $(kubectl get clusterrolebindings \
    -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{range .subjects[*]}{.kind}/{.name} {end}{"\n"}{end}' 2>/dev/null |
    awk -v u="User/$KUSER" '{ for (i = 2; i <= NF; i++) if ($i == u) print $1 }'); do
  kubectl delete clusterrolebinding "$crb" --ignore-not-found >/dev/null 2>&1
done
kubectl delete namespace "$NS" --ignore-not-found --wait=false >/dev/null 2>&1
for f in "$KUSER.key" "$KUSER.csr" "$KUSER.crt" "$KUBECONFIG_FILE"; do
  rm -f "${HOME:?}/${f:?}"
done
rm -f "${KA_STATE:?}/ca.crt"
true
