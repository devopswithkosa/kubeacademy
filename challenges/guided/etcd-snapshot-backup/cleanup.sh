#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl delete namespace etcd-lab --ignore-not-found --wait=false
rm -f "$HOME/etcd-backup.db" "$HOME/etcd-backup.db.part" "$HOME/etcd-members.txt" "$HOME/etcd-restore.txt"
# A test restore into a separate directory is harmless; remove it unless etcd actually uses it.
if [[ -d /var/lib/etcd-from-backup ]] &&
   ! grep -q etcd-from-backup /etc/kubernetes/manifests/etcd.yaml 2>/dev/null; then
  as_root rm -rf /var/lib/etcd-from-backup 2>/dev/null || true
fi
exit 0
