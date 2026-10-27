#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose KUSER  jane carol-dev mike-ops
choose NS     web-team qa-sandbox dev-portal
choose ROLE   pod-reader pod-viewer
derive KUBECONFIG_FILE "$KUSER.kubeconfig"
