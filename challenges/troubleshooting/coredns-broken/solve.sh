#!/usr/bin/env bash
# Reference solution: put the cluster domain back on the kubernetes plugin line, restart CoreDNS.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

zone_re=${BAD_ZONE//./\\.}
fixed="$KA_STATE/Corefile.fixed"
kubectl -n kube-system get configmap coredns -o jsonpath='{.data.Corefile}' |
  sed -E "s/^([[:space:]]*kubernetes[[:space:]]+)${zone_re}([[:space:]])/\\1cluster.local\\2/" > "$fixed"
grep -Eq '^[[:space:]]*kubernetes[[:space:]]+cluster\.local[[:space:]]' "$fixed" ||
  { echo "could not fix the kubernetes plugin line" >&2; exit 1; }
kubectl -n kube-system create configmap coredns --from-file=Corefile="$fixed" \
  --dry-run=client -o yaml | kubectl apply -f - >/dev/null
rm -f "$fixed"

kubectl -n kube-system rollout restart deployment coredns >/dev/null
kubectl -n kube-system rollout status deployment coredns --timeout=180s >/dev/null

# Wait until the client really resolves the kubernetes Service (fresh CoreDNS Pods, no stale cache).
svc_ip=$(kubectl -n default get svc kubernetes -o jsonpath='{.spec.clusterIP}')
for _ in $(seq 1 24); do
  if kubectl -n "$NS" exec dns-client -- nslookup kubernetes.default.svc.cluster.local 2>&1 |
     grep -q "Address:[[:space:]]*$svc_ip\$"; then
    exit 0
  fi
  sleep 5
done
echo "dns-client still can't resolve kubernetes.default.svc.cluster.local" >&2
exit 1
