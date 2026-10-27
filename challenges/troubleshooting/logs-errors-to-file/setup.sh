#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

ensure_ns "$NS"

# The main container's log. Lower-case "error" lines are traps for `grep -i`.
APP_LOG=$(cat <<EOF
2026-10-25T08:00:01Z INFO  starting $POD v2.4.1
2026-10-25T08:00:02Z INFO  connected to database (pool size=10)
2026-10-25T08:00:05Z WARN  slow query took 812ms
2026-10-25T08:00:07Z $MARKER upstream timeout after 30s (order=88121)
2026-10-25T08:00:09Z INFO  retry succeeded after error on order=88121
2026-10-25T08:00:12Z $MARKER could not write audit record: disk quota exceeded
2026-10-25T08:00:15Z DEBUG cache hit ratio 0.93
2026-10-25T08:00:18Z INFO  health check ok
2026-10-25T08:00:21Z $MARKER upstream returned 502 for /v1/charge
2026-10-25T08:00:24Z WARN  error budget at 71%
2026-10-25T08:00:27Z $MARKER lost connection to database, reconnecting
2026-10-25T08:00:30Z INFO  processed 1200 requests
EOF
)
# The sidecar is listed first, so `kubectl logs <pod>` without -c shows the wrong container.
PROXY_LOG=$(cat <<EOF
2026-10-25T08:00:00Z INFO  proxy listening on :8443
2026-10-25T08:00:06Z $MARKER tls handshake failed from 10.0.3.7
2026-10-25T08:00:20Z INFO  config reloaded
EOF
)
indent() { sed 's/^/      /'; }

kubectl -n "$NS" get pod "$POD" >/dev/null 2>&1 || kubectl apply -f - >/dev/null <<YAML
apiVersion: v1
kind: Pod
metadata:
  name: $POD
  namespace: $NS
  labels: {app: $POD}
spec:
  terminationGracePeriodSeconds: 1
  containers:
  - name: proxy
    image: busybox:1.36
    command:
    - sh
    - -c
    - |
      cat <<'LOG'
$(indent <<<"$PROXY_LOG")
      LOG
      while true; do sleep 3600; done
  - name: $CONTAINER
    image: busybox:1.36
    command:
    - sh
    - -c
    - |
      cat <<'LOG'
$(indent <<<"$APP_LOG")
      LOG
      while true; do sleep 3600; done
YAML

grep -F -- "$MARKER" <<<"$APP_LOG" > "$KA_STATE/expected"
kubectl -n "$NS" wait --for=condition=Ready "pod/$POD" --timeout=90s >/dev/null

mkdir -p "$(dirname "$FILE")"
rm -f "$FILE"
