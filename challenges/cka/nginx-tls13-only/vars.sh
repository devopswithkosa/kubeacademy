#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS   secure-site tls-portal secure-web
choose HOST secure.cka-lab.local portal.cka-lab.local login.cka-lab.local
