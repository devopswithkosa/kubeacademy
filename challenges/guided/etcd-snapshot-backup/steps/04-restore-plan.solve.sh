#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

echo 'etcdutl snapshot restore ~/etcd-backup.db --data-dir /var/lib/etcd-from-backup' > ~/etcd-restore.txt
