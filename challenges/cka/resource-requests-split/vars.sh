#!/usr/bin/env bash
# The starting requests (50m / 64Mi) and limits (400m / 640Mi) stay fixed.
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS       blog-prod blog-live cms-prod
choose DEPLOY   cms-web blog-web
number REPLICAS 2 3
# Worked example in solution.md (1000m / 1900Mi allocatable, 200m / 150Mi used by other Pods).
derive EX_CPU      "$(( 800 / REPLICAS ))"
derive EX_MEM      "$(( 1750 / REPLICAS ))"
c=$(( EX_CPU * 9 / 10 / 10 * 10 )); (( c > 400 )) && c=400
m=$(( EX_MEM * 9 / 10 / 10 * 10 )); (( m > 640 )) && m=640
derive EX_CPU_PICK "$c"
derive EX_MEM_PICK "$m"
