#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl delete namespace rbac-lab --ignore-not-found --wait=false
kubectl delete clusterrolebinding rbac-lab-reporter-admin --ignore-not-found
# anything else the candidate may have bound to rbac-lab ServiceAccounts cluster-wide
for crb in $(kubectl get clusterrolebinding -o jsonpath='{range .items[*]}{.metadata.name}{"|"}{.subjects[*].namespace}{"\n"}{end}' 2>/dev/null \
             | awk -F'|' '$2 ~ /(^| )rbac-lab( |$)/ {print $1}'); do
  kubectl delete clusterrolebinding "$crb" --ignore-not-found
done
true
