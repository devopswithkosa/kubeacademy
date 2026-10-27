#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl delete namespace priority-lab --ignore-not-found --wait=false
kubectl delete priorityclass lab-critical lab-batch --ignore-not-found
for node in $(kubectl get nodes -o name 2>/dev/null); do
  for field in capacity allocatable; do
    kubectl patch "$node" --subresource=status --type=json \
      -p="[{\"op\":\"remove\",\"path\":\"/status/$field/kubeacademy.io~1slot\"}]" >/dev/null 2>&1 || true
  done
done
rm -f "$KA_STATE/slot-node"
