#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

# A ClusterRoleBinding made by mistake would outlive the namespace.
for crb in $(kubectl get clusterrolebindings \
    -o jsonpath="{range .items[?(@.roleRef.name==\"$ROLE\")]}{.metadata.name}{\"\\n\"}{end}" 2>/dev/null); do
  kubectl delete clusterrolebinding "$crb" --ignore-not-found >/dev/null 2>&1
done
kubectl delete clusterrole "$ROLE" --ignore-not-found >/dev/null 2>&1
kubectl delete namespace "$NS" --ignore-not-found --wait=false >/dev/null 2>&1
true
