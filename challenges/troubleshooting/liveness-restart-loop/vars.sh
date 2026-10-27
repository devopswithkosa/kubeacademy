#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS         payments billing wallet
choose DEPLOY     ledger invoice-api balance-api
choose WRONG_PORT 8080 8000 8443 81
