#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$NS"

kubectl apply -f - <<YAML
apiVersion: v1
kind: Pod
metadata:
  name: dns-client
  namespace: $NS
spec:
  containers:
  - name: client
    image: busybox:1.36
    command: ["sh", "-c", "sleep 86400"]
YAML
kubectl -n "$NS" wait --for=condition=Ready pod/dns-client --timeout=120s >/dev/null

# Keep a pristine Corefile for restore.sh (only the first time, so re-runs don't save a broken copy).
if [[ ! -s "$KA_STATE/Corefile" ]]; then
  kubectl -n kube-system get configmap coredns -o jsonpath='{.data.Corefile}' > "$KA_STATE/Corefile"
fi
grep -Eq '^[[:space:]]*kubernetes[[:space:]]+cluster\.local[[:space:]]' "$KA_STATE/Corefile" ||
  { echo "Corefile has no 'kubernetes cluster.local' block; can't set up this challenge"; rm -f "$KA_STATE/Corefile"; exit 1; }

# Break it: the kubernetes plugin now serves a different zone, so *.cluster.local falls
# through to the upstream resolvers, which answer NXDOMAIN.
sed -E "s/^([[:space:]]*kubernetes[[:space:]]+)cluster\\.local([[:space:]])/\\1${BAD_ZONE}\\2/" \
  "$KA_STATE/Corefile" > "$KA_STATE/Corefile.broken"
kubectl -n kube-system create configmap coredns --from-file=Corefile="$KA_STATE/Corefile.broken" \
  --dry-run=client -o yaml | kubectl apply -f - >/dev/null 2>&1
rm -f "$KA_STATE/Corefile.broken"

kubectl -n kube-system rollout restart deployment coredns >/dev/null
kubectl -n kube-system rollout status deployment coredns --timeout=120s >/dev/null
echo "cluster DNS reconfigured"
