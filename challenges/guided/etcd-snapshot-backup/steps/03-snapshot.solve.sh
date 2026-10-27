#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ETCD_FLAGS=(--endpoints=https://127.0.0.1:2379
  --cacert=/etc/kubernetes/pki/etcd/ca.crt
  --cert=/etc/kubernetes/pki/etcd/server.crt
  --key=/etc/kubernetes/pki/etcd/server.key)
export ETCDCTL_API=3
as_root etcdctl "${ETCD_FLAGS[@]}" snapshot save ~/etcd-backup.db
etcdutl snapshot status ~/etcd-backup.db -w table
