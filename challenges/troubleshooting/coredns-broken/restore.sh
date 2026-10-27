#!/usr/bin/env bash
# Puts the original Corefile back if cluster.local still doesn't resolve.
source "${KA_LIB:?run via ./lab}/k8s.sh"

BACKUP="$KA_STATE/Corefile"
[[ -s "$BACKUP" ]] || exit 0          # setup never ran
wait_api 120 || exit 0

current=$(kubectl -n kube-system get configmap coredns -o jsonpath='{.data.Corefile}' 2>/dev/null)
available=$(kubectl -n kube-system get deploy coredns -o jsonpath='{.status.availableReplicas}' 2>/dev/null)

if ! grep -Eq '^[[:space:]]*kubernetes[[:space:]]+cluster\.local[[:space:]]' <<<"$current" ||
   grep -qF "kubernetes ${BAD_ZONE:-cluster.local.internal} " <<<"$current" || [[ "${available:-0}" -lt 1 ]]; then
  kubectl -n kube-system create configmap coredns --from-file=Corefile="$BACKUP" \
    --dry-run=client -o yaml | kubectl apply -f - >/dev/null 2>&1
  kubectl -n kube-system rollout restart deployment coredns >/dev/null 2>&1
  kubectl -n kube-system rollout status deployment coredns --timeout=120s >/dev/null 2>&1
  echo "restored original CoreDNS Corefile"
fi
wait_api 60
