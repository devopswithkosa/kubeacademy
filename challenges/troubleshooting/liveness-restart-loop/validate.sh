#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

LP='{.spec.template.spec.containers[0].livenessProbe}'

# Port the liveness probe checks (httpGet or tcpSocket), with a named port resolved to its number.
probe_port() {
  local port
  port=$(jp "deploy/$DEPLOY" "$NS" '{.spec.template.spec.containers[0].livenessProbe.httpGet.port}{.spec.template.spec.containers[0].livenessProbe.tcpSocket.port}')
  if [[ -n "$port" && ! "$port" =~ ^[0-9]+$ ]]; then
    port=$(jp "deploy/$DEPLOY" "$NS" "{.spec.template.spec.containers[0].ports[?(@.name==\"$port\")].containerPort}")
  fi
  echo "$port"
}

# "name restartCount" for every $DEPLOY Pod that is not being deleted.
current_pods() {
  kubectl -n "$NS" get pods -l "app=$DEPLOY" --no-headers \
    -o custom-columns='N:.metadata.name,D:.metadata.deletionTimestamp,R:.status.containerStatuses[0].restartCount' |
    awk '$2 == "<none>" { print $1, $3 }' | sort
}

guard_eq "Container image is unchanged"     nginx:1.27-alpine jp "deploy/$DEPLOY" "$NS" '{.spec.template.spec.containers[0].image}'
guard_sh "Container still has a liveness probe" '[[ -n "$(jp "deploy/$DEPLOY" "$NS" "$LP")" ]]'
check_eq "Liveness probe checks port 80"    80  probe_port
# The broken Deployment is already rolled out and available (no readiness probe), so the
# outcome checks only count once the probe has actually been fixed.
probe_fixed() { [[ "$(probe_port)" == 80 ]]; }

check_sh "Rollout with the fixed probe completes" 'probe_fixed && wait_deploy "$NS" "$DEPLOY" 90s'
check_sh "2 replicas are available with the fixed probe" \
  'probe_fixed && [[ "$(jp "deploy/$DEPLOY" "$NS" "{.status.availableReplicas}")" == 2 ]]'
check_sh "Pods don't restart during a 20s observation" '
  probe_fixed || exit 1
  before=$(current_pods)
  [[ $(grep -c . <<<"$before") -eq 2 ]] || exit 1
  sleep 20
  after=$(current_pods)
  [[ "$before" == "$after" ]] && ! awk "{ if (\$2 != 0) bad=1 } END { exit !bad }" <<<"$after"
'

checks_done
