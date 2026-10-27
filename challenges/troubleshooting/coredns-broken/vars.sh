#!/usr/bin/env bash
# Disruptive challenge: only the client namespace and the wrong zone vary.
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS       dns-check dns-debug netops
choose BAD_ZONE cluster.local.internal cluster.lcoal kube.local
