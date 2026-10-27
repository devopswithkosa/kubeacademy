#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

F="$HOME/etcd-restore.txt"
data_dir() { grep -oE -- '--data-dir[= ]+[^ ]+' "$F" | head -1 | sed -E 's/--data-dir[= ]+//; s#/+$##'; }

check    "~/etcd-restore.txt exists"                   test -s "$F"
check_sh "It uses 'snapshot restore'"                 'grep -q "snapshot restore" "$F"'
check_sh "It restores etcd-backup.db"                 'grep -q "etcd-backup.db" "$F"'
check_sh "It sets --data-dir to a new directory"      'd=$(data_dir); [[ -n "$d" && "$d" != /var/lib/etcd ]]'
check    "The live etcd data dir is untouched (API answers)" api_up

checks_done
