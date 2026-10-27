#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=sts-lab
check_eq "Service web is headless"         None jp svc/web "$NS" '{.spec.clusterIP}'
check_eq "StatefulSet web uses serviceName web" web jp statefulset/web "$NS" '{.spec.serviceName}'
check_eq "volumeClaimTemplate is named www" www jp statefulset/web "$NS" '{.spec.volumeClaimTemplates[0].metadata.name}'
check_sh "StatefulSet web has 2 ready replicas" '
  kubectl -n "$NS" rollout status statefulset/web --timeout=120s >/dev/null 2>&1 &&
  [[ "$(jp statefulset/web "$NS" "{.status.readyReplicas}")" == 2 ]]
'
check    "Pods web-0 and web-1 exist"     kubectl -n "$NS" get pod web-0 web-1
check_eq "PVC www-web-0 is Bound" Bound    jp pvc/www-web-0 "$NS" '{.status.phase}'
check_eq "PVC www-web-1 is Bound" Bound    jp pvc/www-web-1 "$NS" '{.status.phase}'

checks_done
