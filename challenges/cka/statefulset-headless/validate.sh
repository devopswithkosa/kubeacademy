#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

S="sts/$STS"
VCT="{.spec.volumeClaimTemplates[?(@.metadata.name==\"$CLAIM\")]"
PROBE="dns-probe-$$"

# Wait (bounded) for the StatefulSet before looking at Pods, PVCs and DNS.
if kubectl -n "$NS" get "$S" >/dev/null 2>&1; then
  command kubectl -n "$NS" rollout status "$S" --timeout=120s >/dev/null 2>&1
fi

check_eq "Service $SVC is headless (clusterIP: None)"  None  jp "svc/$SVC" "$NS" '{.spec.clusterIP}'
check_sh "Service $SVC has the $REPLICAS StatefulSet Pods as ready endpoints" '
  [[ "$(kubectl -n "$NS" get endpointslices -l "kubernetes.io/service-name=$SVC" \
        -o jsonpath="{range .items[*].endpoints[*]}{.targetRef.name}={.conditions.ready}{\"\\n\"}{end}" |
        grep -cE "^$STS-[0-9]+=true\$")" == "$REPLICAS" ]]
'
check_eq "StatefulSet $STS is governed by $SVC"     "$SVC"      jp "$S" "$NS" '{.spec.serviceName}'
check_sh "StatefulSet runs $REPLICAS Ready replicas of nginx:1.27-alpine" '
  [[ "$(jp "$S" "$NS" "{.spec.replicas}|{.status.readyReplicas}|{.spec.template.spec.containers[0].image}")" == "$REPLICAS|$REPLICAS|nginx:1.27-alpine" ]]
'
check_sh "volumeClaimTemplate $CLAIM: ReadWriteOnce, $SIZE" '
  [[ "$(jp "$S" "$NS" "$VCT.spec.accessModes[*]}")" == ReadWriteOnce &&
     "$(to_mebibytes "$(jp "$S" "$NS" "$VCT.spec.resources.requests.storage}")")" == "$(to_mebibytes "$SIZE")" ]]
'
check_sh "Volume $CLAIM is mounted at $MOUNT_PATH" '
  jp "$S" "$NS" "{range .spec.template.spec.containers[*].volumeMounts[*]}{.name}|{.mountPath}{\"\\n\"}{end}" |
    sed "s|/\$||" | grep -qx "$CLAIM|$MOUNT_PATH"
'
check_sh "PVCs $CLAIM-$STS-0..$((REPLICAS - 1)) are Bound (default StorageClass)" '
  def=$(default_storageclass)
  for i in $(seq 0 $((REPLICAS - 1))); do
    [[ "$(jp "pvc/$CLAIM-$STS-$i" "$NS" "{.status.phase}|{.spec.storageClassName}")" == "Bound|$def" ]] || exit 1
  done
'

# DNS: one temporary busybox Pod resolves every <sts>-N.<svc> name.
dns_ok() {
  local i ip out
  for i in $(seq 0 $((REPLICAS - 1))); do
    ip=$(jp "pod/$STS-$i" "$NS" '{.status.podIP}')
    [[ -n "$ip" ]] || return 1
    out=$(kubectl -n "$NS" exec "$PROBE" -- nslookup "$STS-$i.$SVC.$NS.svc.cluster.local" 2>/dev/null)
    grep -Eq "(^|[^0-9.])${ip//./\\.}([^0-9.:#]|\$)" <<<"$out" || return 1
  done
}
cleanup_probe() { command kubectl -n "$NS" delete pod "$PROBE" --ignore-not-found --wait=false >/dev/null 2>&1; }
trap cleanup_probe EXIT
if kubectl -n "$NS" get "svc/$SVC" >/dev/null 2>&1; then
  kubectl -n "$NS" run "$PROBE" --image=busybox:1.36 --restart=Never --labels=ka-probe=dns \
    -- sleep 120 >/dev/null 2>&1
  command kubectl -n "$NS" wait --for=condition=Ready "pod/$PROBE" --timeout=60s >/dev/null 2>&1
fi
check_sh "Every Pod resolves as $STS-N.$SVC.$NS.svc.cluster.local" 'dns_ok'

checks_done
