#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl delete namespace "$NS" --ignore-not-found --wait=false
HOST="${HOST:-secure.cka-lab.local}"
HOST_RE=${HOST//./\\.}
as_root sed -i "/[[:space:]]$HOST_RE\\([[:space:]]\\|\$\\)/d" /etc/hosts 2>/dev/null
rm -f "$KA_STATE/tls.key" "$KA_STATE/tls.crt"
true
