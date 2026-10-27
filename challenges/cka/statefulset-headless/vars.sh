#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS         cache-cluster queue-cluster kv-cluster
choose STS        cache kvstore web-store
choose SVC        "$STS-headless" "$STS-peers"
number REPLICAS   2 3
choose SIZE       64Mi 100Mi 128Mi
choose CLAIM      data www
fixed  MOUNT_PATH /usr/share/nginx/html
