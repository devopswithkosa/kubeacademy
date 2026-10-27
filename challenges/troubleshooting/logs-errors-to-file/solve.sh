#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

mkdir -p "$(dirname "$FILE")"
kubectl -n "$NS" logs "$POD" -c "$CONTAINER" | grep "$MARKER" > "$FILE"
