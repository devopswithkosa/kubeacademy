#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose POD   static-web node-cache edge-proxy
choose IMAGE nginx:1.27-alpine httpd:2.4-alpine redis:7.2-alpine
choose NS    static-zone edge-pods node-agents
