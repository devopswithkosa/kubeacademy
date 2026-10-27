#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"


# Run curl in a throw-away Pod and print the HTTP status code (000 = no connection).
# Uses the ClusterIP so the result doesn't depend on cluster DNS (another exam task may break it).
http_code() {
  local pod="ka-curl-$RANDOM" phase="" i ip
  ip=$(jp "svc/$APP" "$NS" '{.spec.clusterIP}')
  [[ -n "$ip" ]] || return 1
  kubectl -n "$NS" run "$pod" --image=curlimages/curl:8.10.1 --restart=Never --labels=ka-probe=true \
    --command -- curl -s -o /dev/null -w '%{http_code}' --max-time 5 "http://$ip:80" >/dev/null 2>&1 || return 1
  for i in $(seq 1 30); do
    phase=$(kubectl -n "$NS" get pod "$pod" -o jsonpath='{.status.phase}' 2>/dev/null)
    [[ "$phase" == Succeeded || "$phase" == Failed ]] && break
    sleep 2
  done
  kubectl -n "$NS" logs "$pod" 2>/dev/null
  kubectl -n "$NS" delete pod "$pod" --wait=false >/dev/null 2>&1
}

guard_eq "Deployment Pod labels unchanged (app=$APP, tier=$TIER)" "{\"app\":\"$APP\",\"tier\":\"$TIER\"}" \
  jp "deploy/$APP" "$NS" '{.spec.template.metadata.labels}'
guard_eq "Deployment still wants 2 replicas"   2  jp "deploy/$APP" "$NS" '{.spec.replicas}'
guard_eq "Deployment containerPort is still 80" 80 jp "deploy/$APP" "$NS" '{.spec.template.spec.containers[0].ports[0].containerPort}'
guard_eq "Service still exposes port 80"       80 jp "svc/$APP" "$NS" '{.spec.ports[0].port}'
check_sh "Service has 2 ready endpoints" '
  n=$(kubectl -n "$NS" get endpointslices -l "kubernetes.io/service-name=$APP" \
    -o jsonpath="{range .items[*].endpoints[*]}{.conditions.ready}{\"\n\"}{end}" | grep -cx true)
  (( n >= 2 ))
'
check_sh "Ready endpoints point at container port 80" '
  # one line per slice: "<ports> <ready flags>"; only slices with a ready endpoint count
  slices=$(kubectl -n "$NS" get endpointslices -l "kubernetes.io/service-name=$APP" \
    -o jsonpath="{range .items[*]}{.ports[*].port} {.endpoints[*].conditions.ready}{\"\n\"}{end}" | grep -w true)
  [[ -n "$slices" ]] && awk "\$1 != 80 { bad=1 } END { exit bad }" <<<"$slices"
'
check_eq "HTTP request to the Service on port 80 returns 200" 200 http_code

checks_done
