#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS      reporting report-jobs nightly-reports
choose PC      urgent-reports reports-high report-priority
choose TOP_PC  tier-gold premium-services critical-apps
choose TOP     1000 2500 10000 50000
derive TARGET  "$(( TOP - 1 ))"
derive LOW     "$(( TOP / 2 ))"
