#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

MANIFEST=/etc/kubernetes/manifests/kube-apiserver.yaml

# The manifest fix is the evidence of work. Right after setup the old API server Pod can
# still be answering for a few seconds, so the health checks only count once it's fixed.
manifest_fixed() {
  grep -E -- "--etcd-servers=" "$MANIFEST" | grep -q ":2379" &&
  ! grep -E -- "--etcd-servers=" "$MANIFEST" | grep -q ":2380"
}

check    "--etcd-servers uses the client port 2379"   manifest_fixed
check_sh "API server answers /readyz"                 'manifest_fixed && wait_api 60'
check_sh "kubectl get nodes works"                    'manifest_fixed && kubectl get nodes'
check_sh "kube-apiserver pod is Running" '
  manifest_fixed &&
  kubectl -n kube-system get pods -l component=kube-apiserver --no-headers | grep -q Running
'

checks_done
