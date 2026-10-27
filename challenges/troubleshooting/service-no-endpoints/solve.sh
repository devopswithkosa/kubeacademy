#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n "$NS" patch svc "$APP" --type=json -p="[
  {\"op\":\"replace\",\"path\":\"/spec/selector\",\"value\":{\"app\":\"$APP\",\"tier\":\"$TIER\"}},
  {\"op\":\"replace\",\"path\":\"/spec/ports/0/targetPort\",\"value\":80}]" >/dev/null

# Wait for 2 ready endpoints on port 80.
ok=false
for _ in $(seq 1 24); do
  slices=$(kubectl -n "$NS" get endpointslices -l "kubernetes.io/service-name=$APP" \
    -o jsonpath='{range .items[*]}{.ports[*].port} {.endpoints[*].conditions.ready}{"\n"}{end}')
  ready=$(grep -o -w true <<<"$slices" | grep -c . || true)
  if (( ready >= 2 )) && ! grep -w true <<<"$slices" | awk '$1 != 80 { bad=1 } END { exit !bad }'; then
    ok=true; break
  fi
  sleep 5
done
[[ "$ok" == true ]] || { echo "Service $APP has no ready endpoints on port 80" >&2; exit 1; }

# Then until the datapath answers (the validator curls the ClusterIP once).
ip=$(kubectl -n "$NS" get svc "$APP" -o jsonpath='{.spec.clusterIP}')
pod="ka-solve-curl-$RANDOM"
kubectl -n "$NS" run "$pod" --image=curlimages/curl:8.10.1 --restart=Never --command -- \
  sh -c "for i in \$(seq 1 30); do [ \"\$(curl -s -o /dev/null -w '%{http_code}' --max-time 3 http://$ip:80)\" = 200 ] && exit 0; sleep 2; done; exit 1" >/dev/null
phase=""
for _ in $(seq 1 60); do
  phase=$(kubectl -n "$NS" get pod "$pod" -o jsonpath='{.status.phase}' 2>/dev/null || true)
  [[ "$phase" == Succeeded || "$phase" == Failed ]] && break
  sleep 2
done
kubectl -n "$NS" delete pod "$pod" --wait=false >/dev/null 2>&1 || true
[[ "$phase" == Succeeded ]] || { echo "http://$ip:80 does not return 200" >&2; exit 1; }
