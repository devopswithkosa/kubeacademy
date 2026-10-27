#!/usr/bin/env bash
# Disruptive challenge: only the wrong --config path varies; the fix is the same for all.
source "${KA_LIB:?run via ./lab}/vars.sh"

choose BAD_CONFIG /var/lib/kubelet/config.yml /var/lib/kubelet/kubelet-config.yaml /var/lib/kubelet/conf.yaml
