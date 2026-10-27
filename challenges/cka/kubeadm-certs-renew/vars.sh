#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose OUTFILE /root/apiserver-expiry.txt /opt/cert-expiry.txt /root/certs/apiserver-expires.txt
