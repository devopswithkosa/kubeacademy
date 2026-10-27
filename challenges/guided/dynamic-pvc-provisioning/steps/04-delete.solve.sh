#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n pvc-lab delete pod writer keeper --now
kubectl -n pvc-lab delete pvc data keep
kubectl -n pvc-lab wait --for=delete pvc/data pvc/keep --timeout=120s || true
pv_claims() {
  kubectl get pv -o jsonpath='{range .items[?(@.spec.claimRef.namespace=="pvc-lab")]}{.spec.claimRef.name}{" "}{.status.phase}{"\n"}{end}'
}
for _ in $(seq 1 60); do
  if ! pv_claims | grep -q "^data " && pv_claims | grep -q "^keep Released$"; then exit 0; fi
  sleep 2
done
echo "PVs did not settle" >&2; exit 1
