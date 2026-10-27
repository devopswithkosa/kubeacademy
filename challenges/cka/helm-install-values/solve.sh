#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

helm install "$RELEASE" "$HOME/charts/$CHART" -n "$NS" --create-namespace \
  --set replicaCount="$REPLICAS" --set service.type=NodePort --wait --timeout 3m

helm upgrade "$RELEASE" "$HOME/charts/$CHART" -n "$NS" --reuse-values \
  --set image.tag="$NEW_TAG" --wait --timeout 3m
