#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS        db-ops backup-team data-protection
choose NAME      orders-db-nightly ledger-hourly catalog-daily
choose SCHEDULE  "0 2 * * *" "30 1 * * *" "0 */6 * * *"
number RETENTION 5 14
choose OUTFILE   /root/backups-all.txt /opt/backup-inventory.txt /root/backup-list.txt
derive OTHER_NS  "$NS-archive"
