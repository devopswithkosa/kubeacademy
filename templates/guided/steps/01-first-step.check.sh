#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

check "Deployment 'web' exists" kubectl -n __ID__ get deploy web

checks_done
