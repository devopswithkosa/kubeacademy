#!/usr/bin/env bash
# The sidecar image, the tail command shape and the /var/log mount stay fixed.
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS      cms blog-platform publishing
choose APP     blog-engine news-engine wiki-engine
choose SIDECAR log-shipper log-streamer log-tailer
derive MAIN    "${APP%-engine}"
derive LOGFILE "/var/log/$APP.log"
