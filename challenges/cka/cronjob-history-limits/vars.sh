#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS                batch-reports nightly-ops data-sync
choose CRONJOB           report-gen log-rotate db-backup
choose SCHEDULE          "*/30 * * * *" "15 */2 * * *" "0 3 * * *"
choose MESSAGE           "report finished" "rotation done" "backup complete"
choose SUCCESS_LIMIT     2 4 5
choose FAILED_LIMIT      2 3 4
choose STARTING_DEADLINE 60 120 180
choose BACKOFF           2 3 4
choose ACTIVE_DEADLINE   60 90 120
derive JOB               "$CRONJOB-manual"
