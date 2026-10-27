#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"
source "$CHALLENGE_DIR/etcd-common.sh"

as_root mkdir -p "$(dirname "$SNAP")"
as_root env ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  snapshot save "$SNAP"

kubectl delete namespace "$MARKER" --timeout=120s

as_root etcdutl snapshot restore "$SNAP" --data-dir "$DATADIR"

live=$(vol_path "$MANIFEST" etcd-data)
as_root sed -i "s#^\([[:space:]]*path:[[:space:]]*\)${live}/\{0,1\}[[:space:]]*\$#\1${DATADIR}#" "$MANIFEST"

# Wait for the kubelet to recreate etcd from the new directory and for the API server.
sleep 15
for _ in $(seq 1 48); do
  if api_up && [[ "$(pod_hostdir)" == "${DATADIR%/}" ]] && etcd_pod_ready; then break; fi
  sleep 5
done
wait_api 240
kubectl get namespace "$MARKER" >/dev/null
