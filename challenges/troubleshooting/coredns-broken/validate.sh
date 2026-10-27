#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

COREFILE=$(jp configmap/coredns kube-system '{.data.Corefile}')
SVC_IP=$(jp svc/kubernetes default '{.spec.clusterIP}')

# Retry for up to ~60s: CoreDNS may still be reloading, and negative answers are cached for 30s.
resolves() {
  local i out
  for i in $(seq 1 12); do
    out=$(kubectl -n "$NS" exec dns-client -- nslookup kubernetes.default.svc.cluster.local 2>&1)
    grep -q "Address:[[:space:]]*$SVC_IP\$" <<<"$out" && return 0
    sleep 5
  done
  return 1
}

check_sh "Corefile's kubernetes plugin serves cluster.local" '
  grep -Eq "^[[:space:]]*kubernetes[[:space:]]+cluster\.local[[:space:]]" <<<"$COREFILE" &&
  ! grep -Eq "^[[:space:]]*kubernetes[[:space:]](.*[[:space:]])?${BAD_ZONE//./\\.}([[:space:]]|\$)" <<<"$COREFILE"
'
guard    "CoreDNS rollout is complete"                     wait_deploy kube-system coredns 90s
guard_sh "All CoreDNS Pods are Ready" '
  want=$(jp deploy/coredns kube-system "{.spec.replicas}")
  [[ -n "$want" && "$want" -ge 1 && "$(jp deploy/coredns kube-system "{.status.readyReplicas}")" == "$want" ]]
'
check    "dns-client resolves kubernetes.default.svc.cluster.local to $SVC_IP" resolves

checks_done
