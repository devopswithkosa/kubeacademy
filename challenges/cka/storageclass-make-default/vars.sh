#!/usr/bin/env bash
# Provisioner and binding mode stay fixed (the cluster runs local-path); the class name varies.
source "${KA_LIB:?run via ./lab}/vars.sh"

choose SC_NAME fast-local local-ssd node-local
