#!/usr/bin/env bash
# Reference solution, run by `lab selftest --solve`. It must make every check in validate.sh pass,
# without user input, and wait until the cluster has settled.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n "$NS" scale deployment demo --replicas="$REPLICAS"
wait_deploy "$NS" demo
