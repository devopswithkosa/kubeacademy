#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=pvc-lab
# "<claim> <phase>" for every PV that belongs to a claim in this namespace.
pv_claims() {
  kubectl get pv -o jsonpath='{range .items[?(@.spec.claimRef.namespace=="pvc-lab")]}{.spec.claimRef.name}{" "}{.status.phase}{"\n"}{end}'
}

check_sh "PVCs data and keep are deleted" '
  ! kubectl -n "$NS" get pvc data >/dev/null 2>&1 && ! kubectl -n "$NS" get pvc keep >/dev/null 2>&1
'
check_sh "The PV of data (Delete) is gone" '
  for i in $(seq 1 12); do
    pv_claims | grep -q "^data " || exit 0
    sleep 5
  done
  exit 1
'
check_sh "The PV of keep (Retain) still exists and is Released" '
  for i in $(seq 1 6); do
    pv_claims | grep -q "^keep Released$" && exit 0
    sleep 5
  done
  exit 1
'

checks_done
