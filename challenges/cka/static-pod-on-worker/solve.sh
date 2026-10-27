#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"
source "$CHALLENGE_DIR/static-common.sh"

DIR=$(static_dir)
MANIFEST=$(kubectl run "$POD" -n "$NS" --image="$IMAGE" --dry-run=client -o yaml)
on_node "$WORKER" "mkdir -p $(printf %q "$DIR") && cat > $(printf %q "$DIR/$POD.yaml") <<'KA_EOF'
$MANIFEST
KA_EOF"

for _ in $(seq 1 36); do
  [[ "$(kubectl -n "$NS" get pod "$POD-$WORKER" -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null)" == True ]] && break
  sleep 5
done
