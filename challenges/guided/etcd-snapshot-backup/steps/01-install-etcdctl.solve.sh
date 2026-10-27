#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

if ! command -v etcdctl >/dev/null 2>&1 || ! command -v etcdutl >/dev/null 2>&1; then
  ETCD_VER=v$(kubectl -n kube-system get pod -l component=etcd \
    -o jsonpath='{.items[0].spec.containers[0].image}' | sed 's/.*://; s/-.*//')
  ARCH=$(dpkg --print-architecture)
  curl -fsSL "https://github.com/etcd-io/etcd/releases/download/${ETCD_VER}/etcd-${ETCD_VER}-linux-${ARCH}.tar.gz" | tar xz -C /tmp
  as_root cp "/tmp/etcd-${ETCD_VER}-linux-${ARCH}/etcdctl" "/tmp/etcd-${ETCD_VER}-linux-${ARCH}/etcdutl" /usr/local/bin/
fi
ETCDCTL_API=3 etcdctl version
