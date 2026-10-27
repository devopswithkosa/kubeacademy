#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS        billing-ops gateway-ops search-ops
choose POD       payment-gateway search-indexer auth-proxy
choose CONTAINER app server worker
choose MARKER    ERROR FATAL
choose FILE      /opt/ka-answers/error-lines.log /opt/ka-answers/incident.log /root/pod-errors.log
