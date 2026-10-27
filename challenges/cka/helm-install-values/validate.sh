#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

SEL="app.kubernetes.io/instance=$RELEASE"
# STATUS / REVISION from `helm status`, falling back to the `helm list -o json` entry.
status_field() {
  local v key
  v=$(helm -n "$NS" status "$RELEASE" 2>/dev/null | awk -v k="$1:" '$1 == k { print $2; exit }')
  if [[ -z "$v" ]]; then
    key=$(tr '[:upper:]' '[:lower:]' <<< "$1")
    v=$(helm -n "$NS" list -a -o json 2>/dev/null | tr '{' '\n' | grep "\"name\":\"$RELEASE\"" |
      grep -oE "\"$key\":\"?[^\",}]*" | head -1 | sed -E 's/.*:"?//')
  fi
  echo "$v"
}
deploy_field() { kubectl -n "$NS" get deploy -l "$SEL" -o jsonpath="{.items[0]$1}" 2>/dev/null; }

check_sh "Release '$RELEASE' in '$NS' was installed from chart '$CHART'" '
  helm -n "$NS" list -a -o json 2>/dev/null |
    grep -Eq "\"name\":\"$RELEASE\"[^}]*\"chart\":\"$CHART-[0-9]"
'
check_eq "Release status is deployed"            deployed     status_field STATUS
check_eq "Release is at revision 2"              2            status_field REVISION
check_eq "Deployment has $REPLICAS replicas"     "$REPLICAS"  deploy_field '.spec.replicas'
check_eq "Pods run nginx:$NEW_TAG"               "nginx:$NEW_TAG"  deploy_field '.spec.template.spec.containers[0].image'
check_sh "$REPLICAS Pods are Ready" '
  for i in $(seq 1 12); do
    [[ "$(deploy_field .status.readyReplicas)" == "$REPLICAS" &&
       "$(deploy_field .status.updatedReplicas)" == "$REPLICAS" ]] && exit 0
    sleep 5
  done
  exit 1
'
check_eq "Service type is NodePort"              NodePort \
  kubectl -n "$NS" get svc -l "$SEL" -o jsonpath='{.items[0].spec.type}'

guard    "Chart files in ~/charts/$CHART unchanged"   sha256sum --quiet -c "$KA_STATE/chart.sha256"

checks_done
