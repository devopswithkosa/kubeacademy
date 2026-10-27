#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=psa-lab

kubectl label --overwrite namespace "$NS" pod-security.kubernetes.io/enforce=restricted
kubectl -n "$NS" rollout restart deployment web

# Wait for the ReplicaSet controller to record the rejection.
for _ in $(seq 1 45); do
  kubectl -n "$NS" get events --field-selector reason=FailedCreate -o jsonpath='{.items[*].message}' 2>/dev/null \
    | grep -q "violates PodSecurity" && exit 0
  sleep 2
done
echo "no PodSecurity rejection event seen" >&2
exit 1
