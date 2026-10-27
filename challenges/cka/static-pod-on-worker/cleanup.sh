#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"
source "$CHALLENGE_DIR/static-common.sh"

if [[ -n "$WORKER" ]]; then
  for f in $(static_files); do
    on_node "$WORKER" "rm -f $(printf %q "$f")"
  done
fi
kubectl delete namespace "$NS" --ignore-not-found --wait=false >/dev/null 2>&1
true
