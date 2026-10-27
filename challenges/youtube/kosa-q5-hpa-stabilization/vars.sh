#!/usr/bin/env bash
# Fixed values: the same names and numbers as the video, so you can follow along.
source "${KA_LIB:?run via ./lab}/vars.sh"

fixed NS           autoscale
fixed APP          apache-deployment
fixed HPA          apache-server
fixed CPU_PCT      50
fixed MIN_REPLICAS 1
fixed MAX_REPLICAS 4
fixed WINDOW       30
