#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS       inventory catalog warehouse
derive DB       "$NS-db"
derive PV       "$NS-pv"
choose SIZE_MI  250 300 500
derive SIZE     "${SIZE_MI}Mi"
