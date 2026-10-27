#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n "$NS" set image "deployment/$APP" nginx="nginx:$NEW_TAG"
kubectl -n "$NS" annotate "deployment/$APP" kubernetes.io/change-cause="$CAUSE" --overwrite
kubectl -n "$NS" rollout status "deployment/$APP" --timeout=180s

kubectl -n "$NS" rollout undo "deployment/$APP"
kubectl -n "$NS" rollout status "deployment/$APP" --timeout=180s

mkdir -p "$(dirname "$HISTORY_FILE")"
kubectl -n "$NS" rollout history "deployment/$APP" > "$HISTORY_FILE"
cat "$HISTORY_FILE"
