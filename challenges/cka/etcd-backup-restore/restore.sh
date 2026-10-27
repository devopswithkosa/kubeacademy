#!/usr/bin/env bash
# Repairs the control plane only if it is still broken, then waits for the API server.
source "${KA_LIB:?run via ./lab}/k8s.sh"
source "$CHALLENGE_DIR/etcd-common.sh"

# Static Pod manifests that were moved out of the folder and never put back.
for m in $CP_MANIFESTS; do
  if [[ -f "$KA_STATE/$m.yaml" ]] && ! as_root test -f "$MANIFEST_DIR/$m.yaml"; then
    as_root cp "$KA_STATE/$m.yaml" "$MANIFEST_DIR/$m.yaml"
    echo "put $m.yaml back into $MANIFEST_DIR"
  fi
done

# Give a restarting etcd/API server a chance before touching anything else.
if ! wait_api 90; then
  for m in $CP_MANIFESTS; do
    if [[ -f "$KA_STATE/$m.yaml" ]] && ! as_root cmp -s "$KA_STATE/$m.yaml" "$MANIFEST_DIR/$m.yaml"; then
      as_root cp "$KA_STATE/$m.yaml" "$MANIFEST_DIR/$m.yaml"
      echo "restored the original $m.yaml"
    fi
  done
fi
wait_api 240
