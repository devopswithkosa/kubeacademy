#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS       analytics reporting etl-jobs
choose APP      report-builder etl-runner cube-loader
number REPLICAS 2 3
# The value copied from the big production nodes, and the value the team measured.
choose BIG_REQ  6Gi 8Gi 10Gi
choose MEM_REQ  64Mi 96Mi 128Mi
