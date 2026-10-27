#!/usr/bin/env bash
# Reference solution: point --etcd-servers back at the etcd client port and wait for the API.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

MANIFEST=/etc/kubernetes/manifests/kube-apiserver.yaml

as_root sed -i '/--etcd-servers=/s/:2380/:2379/g' "$MANIFEST"
grep -E -- "--etcd-servers=" "$MANIFEST"

# The kubelet notices the changed manifest and replaces the Pod. Give it time to swap, so an
# old instance that is still answering doesn't make us finish too early.
sleep 20
wait_api 300

# Wait until the API is stable and the mirror Pod reports Running.
ok=0
for _ in $(seq 1 60); do
  if api_up && kubectl get nodes >/dev/null 2>&1 &&
     kubectl -n kube-system get pods -l component=kube-apiserver --no-headers 2>/dev/null | grep -q Running; then
    ok=$(( ok + 1 ))
    (( ok >= 3 )) && break
  else
    ok=0
  fi
  sleep 5
done
(( ok >= 3 ))
kubectl get nodes
