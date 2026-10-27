#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose APP      session-cache order-worker report-api
choose NS       maintenance-demo ops-window patch-night
number REPLICAS 2 3
