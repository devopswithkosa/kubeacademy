#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl apply -f - <<YAML
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: $SC_NAME
provisioner: rancher.io/local-path
volumeBindingMode: WaitForFirstConsumer
YAML

kubectl patch storageclass "$SC_NAME" \
  -p '{"metadata":{"annotations":{"storageclass.kubernetes.io/is-default-class":"true"}}}'

# Un-mark every other default (GA and beta annotation).
JP='{range .items[*]}{.metadata.name}|{.metadata.annotations.storageclass\.kubernetes\.io/is-default-class}|{.metadata.annotations.storageclass\.beta\.kubernetes\.io/is-default-class}{"\n"}{end}'
kubectl get storageclass -o jsonpath="$JP" | while IFS='|' read -r sc ga beta; do
  [[ -z "$sc" || "$sc" == "$SC_NAME" ]] && continue
  if [[ "$ga" == true ]]; then
    kubectl patch storageclass "$sc" \
      -p '{"metadata":{"annotations":{"storageclass.kubernetes.io/is-default-class":"false"}}}'
  fi
  if [[ "$beta" == true ]]; then
    kubectl patch storageclass "$sc" \
      -p '{"metadata":{"annotations":{"storageclass.beta.kubernetes.io/is-default-class":"false"}}}'
  fi
done
kubectl get storageclass
