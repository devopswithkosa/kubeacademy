#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"
source "$CHALLENGE_DIR/etcd-common.sh"

[[ -f "$MANIFEST" ]] || as_root test -f "$MANIFEST" ||
  { echo "run this on the control plane node ($MANIFEST not found)"; exit 1; }
api_up || { echo "the API server is not reachable"; exit 1; }

# Pristine copies of every control-plane manifest for restore.sh/cleanup.sh (first run only,
# so a re-run never saves a modified copy).
for m in $CP_MANIFESTS; do
  if [[ ! -f "$KA_STATE/$m.yaml" ]] && as_root test -f "$MANIFEST_DIR/$m.yaml"; then
    as_root cp "$MANIFEST_DIR/$m.yaml" "$KA_STATE/$m.yaml"
  fi
done

ensure_etcd_tools

# Clean starting point: no snapshot yet, the restore target does not exist.
as_root rm -f "${SNAP:?}"
as_root mkdir -p "$(dirname "$SNAP")"
live=$(vol_path "$MANIFEST" etcd-data)
if [[ -n "$live" && "${DATADIR%/}" != "$live" ]]; then
  as_root rm -rf "${DATADIR:?}"
fi

# The marker that proves the restored data really comes from the snapshot.
ensure_ns "$MARKER"
kubectl label namespace "$MARKER" kubeacademy.io/marker=etcd-restore --overwrite >/dev/null
kubectl -n "$MARKER" create configmap restore-proof --from-literal=created="$(date -u +%FT%TZ)" \
  --dry-run=client -o yaml | kubectl apply -f - >/dev/null
echo "namespace $MARKER created; etcd data dir is currently ${live:-unknown}"
