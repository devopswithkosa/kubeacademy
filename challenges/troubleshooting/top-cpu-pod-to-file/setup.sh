#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$NS"
ensure_metrics_server

BURN='while :; do :; done'
IDLE='while true; do sleep 3600; done'

pod() {  # pod <name> <app label> <cpu limit|""> <script>
  local limits=""
  [[ -n "$3" ]] && limits="limits: {cpu: $3, memory: 32Mi}"
  cat <<YAML
---
apiVersion: v1
kind: Pod
metadata:
  name: $1
  namespace: $NS
  labels: {app: $2, tier: batch}
spec:
  terminationGracePeriodSeconds: 1
  containers:
  - name: worker
    image: busybox:1.36
    command: ["sh", "-c", "$4"]
    resources:
      requests: {cpu: 10m, memory: 8Mi}
      $limits
YAML
}

# One hog (150m), one moderately busy Pod (40m) and one idle Pod share the label;
# the decoy with another label burns more than all of them.
moderate_done=false
{
  for s in 7xk2p m9q4t c3v8r; do
    if [[ "$s" == "$BURN_SUFFIX" ]]; then pod "$SEL_APP-$s" "$SEL_APP" 150m "$BURN"
    elif [[ "$moderate_done" == false ]]; then pod "$SEL_APP-$s" "$SEL_APP" 40m "$BURN"; moderate_done=true
    else pod "$SEL_APP-$s" "$SEL_APP" "" "$IDLE"
    fi
  done
  pod "$DECOY-5d8fw" "$DECOY" 250m "$BURN"
} | kubectl apply -f - >/dev/null

kubectl -n "$NS" wait --for=condition=Ready pod --all --timeout=120s >/dev/null

# Re-run: no stale answer.
mkdir -p "$(dirname "$FILE")"
rm -f "$FILE"

# metrics-server needs a couple of scrapes before `kubectl top` reports CPU for new Pods.
echo "waiting for metrics (up to ~3 min)..."
for _ in $(seq 1 36); do
  top=$(kubectl -n "$NS" top pod -l app="$SEL_APP" --sort-by=cpu --no-headers 2>/dev/null | awk 'NR==1{print $1}')
  [[ "$top" == "$BURNER" ]] && { echo "metrics available"; exit 0; }
  sleep 5
done
echo "warning: kubectl top does not report the expected data yet; give it another minute"
