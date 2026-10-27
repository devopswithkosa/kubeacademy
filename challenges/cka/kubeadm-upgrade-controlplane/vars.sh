#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

# The target is the next minor release after the kubeadm installed on this node.
# (Falls back to a sample value where kubeadm isn't installed, e.g. `lab lint` on a laptop.)
_cur=$(kubeadm version -o short 2>/dev/null || true)
[[ "$_cur" =~ ^v([0-9]+)\.([0-9]+)\.[0-9]+ ]] || _cur=v1.34.0
[[ "$_cur" =~ ^v([0-9]+)\.([0-9]+)\.[0-9]+ ]]
fixed FROM_VERSION "$_cur"
fixed TO_MINOR     "${BASH_REMATCH[1]}.$(( BASH_REMATCH[2] + 1 ))"
