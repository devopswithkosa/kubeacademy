#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

export ETCDCTL_API=3
F="$HOME/etcd-backup.db"
snapshot_status() {
  if command -v etcdutl >/dev/null 2>&1; then etcdutl snapshot status "$F" -w table
  else etcdctl snapshot status "$F" -w table
  fi
}

check    "~/etcd-backup.db exists"                 test -f "$F"
check_sh "It is larger than 100 KiB"              '(( $(stat -c %s "$F") > 102400 ))'
check    "snapshot status reads it (valid snapshot)" snapshot_status

checks_done
