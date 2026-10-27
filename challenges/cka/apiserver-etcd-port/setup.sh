#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

MANIFEST=/etc/kubernetes/manifests/kube-apiserver.yaml
[[ -f "$MANIFEST" ]] || { echo "run this on the control plane node ($MANIFEST not found)"; exit 1; }

# Keep a pristine copy for restore.sh (only the first time, so re-runs don't save a broken copy).
[[ -f "$KA_STATE/kube-apiserver.yaml" ]] || as_root cp "$MANIFEST" "$KA_STATE/kube-apiserver.yaml"

# Point only the etcd client URL at the peer port.
as_root sed -i '/--etcd-servers=/s/:2379/:2380/g' "$MANIFEST"
echo "kube-apiserver now points at the etcd peer port; it will crash within ~30s"
