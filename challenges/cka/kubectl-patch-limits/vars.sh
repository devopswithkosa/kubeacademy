#!/usr/bin/env bash
# Requests (100m / 128Mi), the starting limits (200m / 256Mi) and 2 replicas stay fixed.
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS         billing invoicing accounts-payable
choose DEPLOY     invoice-api ledger-api payout-api
choose CPU_LIMIT_M 400 500 600 750
choose MEM_LIMIT_MI 384 512 768
derive CPU_LIMIT  "${CPU_LIMIT_M}m"
derive MEM_LIMIT  "${MEM_LIMIT_MI}Mi"
