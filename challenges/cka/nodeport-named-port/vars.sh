#!/usr/bin/env bash
# nginx always listens on container port 80; names, the Service port and the node port vary.
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS        ticketing ticket-desk event-tickets
choose DEPLOY    ticket-web booking-web
derive SVC       "${DEPLOY%-web}-nodeport"
choose PORT_NAME http web http-web
choose SVC_PORT  80 8080
choose NODE_PORT 30080 30180 31080 32080
