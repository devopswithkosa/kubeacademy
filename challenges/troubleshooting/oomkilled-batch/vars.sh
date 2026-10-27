#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS     etl reporting ingest
choose DEPLOY transformer aggregator loader
# How much one batch holds (MiB), the too-small limit, and the limit the task asks for.
choose VARIANT 1 2 3
case "$VARIANT" in
  1) derive BATCH_MB 64; derive OLD_LIMIT 32Mi; derive MIN_LIMIT 128Mi; derive MIN_LIMIT_MI 128 ;;
  2) derive BATCH_MB 96; derive OLD_LIMIT 48Mi; derive MIN_LIMIT 192Mi; derive MIN_LIMIT_MI 192 ;;
  3) derive BATCH_MB 80; derive OLD_LIMIT 40Mi; derive MIN_LIMIT 160Mi; derive MIN_LIMIT_MI 160 ;;
esac
derive BATCH_CMD "while true; do echo loading batch; dd if=/dev/zero of=/dev/null bs=${BATCH_MB}M count=1; echo batch done; sleep 10; done"
