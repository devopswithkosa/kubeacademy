#!/usr/bin/env bash
# An upgrade can't be rolled back with kubeadm. Only make sure the node is usable again.
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl uncordon "$(ka_controlplane)" >/dev/null 2>&1 || true
rm -f "$KA_STATE/kubelet-version-before"
echo "note: the cluster stays on the upgraded version (kubeadm cannot downgrade)"
true
