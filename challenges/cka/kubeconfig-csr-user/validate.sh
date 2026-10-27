#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

KC="$HOME/$KUBECONFIG_FILE"
CSR="csr/$KUSER"
# kubectl as the new user, never falling back to the admin kubeconfig.
ukubectl() { [[ -s "$KC" ]] && command kubectl --kubeconfig "$KC" --request-timeout=15s "$@"; }

csr_cn() {
  jp "$CSR" "" '{.spec.request}' | base64 -d 2>/dev/null |
    openssl req -noout -subject -nameopt multiline 2>/dev/null |
    sed -n 's/^ *commonName *= *//p'
}
key_matches_csr() {
  [[ -s "$HOME/$KUSER.key" && -s "$HOME/$KUSER.csr" ]] &&
  [[ "$(openssl pkey -in "$HOME/$KUSER.key" -pubout 2>/dev/null | sha256sum)" == \
     "$(openssl req -in "$HOME/$KUSER.csr" -noout -pubkey 2>/dev/null | sha256sum)" ]]
}
crt_is_issued_one() {
  local issued
  issued=$(jp "$CSR" "" '{.status.certificate}' | base64 -d 2>/dev/null |
    openssl x509 -noout -fingerprint 2>/dev/null)
  [[ -n "$issued" && "$issued" == "$(openssl x509 -in "$HOME/$KUSER.crt" -noout -fingerprint 2>/dev/null)" ]]
}
can_as_user() { [[ "$(kubectl auth can-i "$@" --as="$KUSER" 2>/dev/null)" == yes ]]; }

check    "~/$KUSER.key and ~/$KUSER.csr exist and belong together" key_matches_csr
check_eq "CSR '$KUSER' has CN '$KUSER'"                       "$KUSER"  csr_cn
check_eq "CSR uses signer kubernetes.io/kube-apiserver-client" kubernetes.io/kube-apiserver-client \
  jp "$CSR" "" '{.spec.signerName}'
check_sh "CSR is approved and a certificate was issued" '
  [[ "$(jp "$CSR" "" "{.status.conditions[?(@.type==\"Approved\")].status}")" == True ]] &&
  [[ -n "$(jp "$CSR" "" "{.status.certificate}")" ]]
'
check    "~/$KUSER.crt is the issued certificate"              crt_is_issued_one
check_eq "Kubeconfig current context is '$KUSER'"             "$KUSER"  ukubectl config current-context
check_eq "Kubeconfig authenticates as '$KUSER'"               "$KUSER" \
  ukubectl auth whoami -o jsonpath='{.status.userInfo.username}'
check_sh "Role '$ROLE' in '$NS' lets $KUSER get and list pods" '
  kubectl -n "$NS" get role "$ROLE" &&
  can_as_user get pods -n "$NS" && can_as_user list pods -n "$NS"
'
check    "kubectl --kubeconfig ~/$KUBECONFIG_FILE -n $NS get pods works" ukubectl -n "$NS" get pods

guard_sh "$KUSER cannot list secrets in '$NS'"   '! can_as_user list secrets -n "$NS"'
guard_sh "$KUSER cannot delete pods in '$NS'"    '! can_as_user delete pods -n "$NS"'
guard_sh "$KUSER cannot list pods in 'default'"  '! can_as_user list pods -n default'

checks_done
