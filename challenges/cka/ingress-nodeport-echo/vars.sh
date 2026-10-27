#!/usr/bin/env bash
# The echoserver container always listens on 8080; the Service port, names, host and path vary.
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS       echo-zone echo-lab echo-demo
choose SVC      echo-svc echo-nodeport echo-http
choose SVC_PORT 8080 80 9090
choose ING_HOST example.org echo.example.com demo.example.net
choose ING_PATH /echo /api /hello
