#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

CRT=/etc/kubernetes/pki/apiserver.crt
ORIG_SERIAL=$(cat "$KA_STATE/apiserver.serial" 2>/dev/null)
ORIG_END=$(cat "$KA_STATE/apiserver.enddate" 2>/dev/null)

cert_field() { as_root openssl x509 -in "$1" -noout "-$2" 2>/dev/null | cut -d= -f2-; }
served_serial() {
  echo | timeout 10 openssl s_client -connect 127.0.0.1:6443 2>/dev/null |
    openssl x509 -noout -serial 2>/dev/null | cut -d= -f2-
}

# Renewed = a new certificate (new serial) that is valid for longer than the original.
renewed() {
  local s end
  s=$(cert_field "$CRT" serial)
  end=$(date -d "$(cert_field "$CRT" enddate)" +%s 2>/dev/null)
  [[ -n "$s" && -n "$ORIG_SERIAL" && "$s" != "$ORIG_SERIAL" && -n "$end" ]] && (( end > ${ORIG_END:-0} ))
}

# The API server picks the new file up after a restart (or its periodic reload): poll a little.
serves_renewed() {
  renewed || return 1
  local want i
  want=$(cert_field "$CRT" serial)
  for i in $(seq 1 18); do
    [[ "$(served_serial)" == "$want" ]] && return 0
    sleep 5
  done
  return 1
}

check    "$OUTFILE has kubeadm's expiry line for 'apiserver'" \
  as_root grep -Eq '^apiserver[[:space:]]+[A-Z][a-z]{2} [0-9]{1,2}, [0-9]{4} [0-9]{2}:[0-9]{2}' "$OUTFILE"
check    "apiserver.crt was renewed (new serial, later expiry)"   renewed
check    "kube-apiserver serves the renewed certificate"          serves_renewed
check_sh "API server is healthy"                                  'renewed && wait_api 120 && kubectl get nodes'

guard_sh "Only the apiserver certificate was renewed (apiserver-kubelet-client unchanged)" '
  orig=$(cat "$KA_STATE/kubelet-client.serial" 2>/dev/null)
  [[ -z "$orig" || "$(cert_field /etc/kubernetes/pki/apiserver-kubelet-client.crt serial)" == "$orig" ]]
'

checks_done
