#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

for _ in $(seq 1 36); do
  top=$(kubectl -n "$NS" top pod -l app="$SEL_APP" --sort-by=cpu --no-headers 2>/dev/null | awk 'NR==1{print $1}')
  [[ -n "$top" ]] && break
  sleep 5
done
mkdir -p "$(dirname "$FILE")"
echo "$top" > "$FILE"
