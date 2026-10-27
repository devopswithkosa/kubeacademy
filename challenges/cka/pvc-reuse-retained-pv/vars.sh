#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS       inventory catalog warehouse
derive DB       "$NS-db"
derive PV       "$NS-pv"
choose SIZE_MI  320 400 512
derive SIZE     "${SIZE_MI}Mi"
