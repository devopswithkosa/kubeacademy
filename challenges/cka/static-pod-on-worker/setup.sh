#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"
source "$CHALLENGE_DIR/static-common.sh"

[[ -n "$WORKER" && "$WORKER" != "$(ka_controlplane)" ]] || { echo "this challenge needs a worker node"; exit 1; }
on_node "$WORKER" true || { echo "cannot reach $WORKER over ssh"; exit 1; }

ensure_ns "$NS"
# Start clean on a re-run: no manifest for this Pod on the worker yet.
for f in $(static_files); do
  on_node "$WORKER" "rm -f $(printf %q "$f")"
done
echo "static Pod directory on $WORKER: $(static_dir)"
