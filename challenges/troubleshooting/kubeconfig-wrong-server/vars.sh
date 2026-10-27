#!/usr/bin/env bash
# Disruptive challenge (breaks root's kubeconfig): only the wrong port varies.
source "${KA_LIB:?run via ./lab}/vars.sh"

choose BAD_PORT 6433 6444 7443
