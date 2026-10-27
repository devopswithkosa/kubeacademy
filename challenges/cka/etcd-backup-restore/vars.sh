#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose SNAP    /opt/etcd-backup.db /root/backup/etcd-snapshot.db /var/backups/etcd-snap.db
choose DATADIR /var/lib/etcd-restored /var/lib/etcd-from-backup /var/lib/etcd-new
choose MARKER  ledger-history billing-archive audit-records
