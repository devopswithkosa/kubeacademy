#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS     analytics reporting bi
choose DEPLOY warehouse metrics-db events-db
derive PVC    "$DEPLOY-data"
choose BAD_SC fast-ssd premium-rwo gp3-encrypted
choose SIZE   1Gi 2Gi
