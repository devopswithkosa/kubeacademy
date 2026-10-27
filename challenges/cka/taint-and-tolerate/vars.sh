#!/usr/bin/env bash
# The effect stays NoSchedule: NoExecute would evict other tasks' Pods from the worker.
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS          restricted-zone reserved-zone secure-zone
choose POD         tolerant-app privileged-job special-app
choose TAINT_KEY   PERMISSION dedicated clearance
choose TAINT_VALUE granted special restricted
