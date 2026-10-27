#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

DEP=deploy/$DEPLOY
S=svc/$SVC
PORT80='{.spec.template.spec.containers[0].ports[?(@.containerPort==80)]'
SVCPORT="{.spec.ports[?(@.port==$SVC_PORT)]"
NODE_IP=$(ka_node_ip "$(ka_worker)")

ready_endpoints() {
  kubectl -n "$NS" get endpointslices -l "kubernetes.io/service-name=$SVC" \
    -o jsonpath='{range .items[*].endpoints[?(@.conditions.ready==true)]}{.addresses[0]}{"\n"}{end}' |
    grep -c .
}

guard    "Rollout is complete"                       wait_deploy "$NS" "$DEPLOY" 60s
check_eq "Container port 80 is named $PORT_NAME"  "$PORT_NAME"  jp "$DEP" "$NS" "$PORT80.name}"
check_eq "Container port 80 uses TCP"          TCP   jp "$DEP" "$NS" "$PORT80.protocol}"
check_sh "2 Ready Pods declare container port 80 named $PORT_NAME" '
  n=$(kubectl -n "$NS" get pods -l "app=$DEPLOY" \
    -o jsonpath="{range .items[*]}{.spec.containers[0].ports[?(@.containerPort==80)].name} {.status.conditions[?(@.type==\"Ready\")].status}{\"\\n\"}{end}" |
    grep -c "^$PORT_NAME True$")
  (( n >= 2 ))
'
guard_eq "2 replicas are available"            2     jp "$DEP" "$NS" '{.status.availableReplicas}'
check    "Service '$SVC' exists"                    kubectl -n "$NS" get "$S"
check_eq "Service type is NodePort"            NodePort  jp "$S" "$NS" '{.spec.type}'
check_eq "Service port $SVC_PORT uses TCP"     TCP   jp "$S" "$NS" "$SVCPORT.protocol}"
check_match "Service port $SVC_PORT targets container port 80"  "^(80|$PORT_NAME)\$"  jp "$S" "$NS" "$SVCPORT.targetPort}"
check_eq "Service nodePort is $NODE_PORT"      "$NODE_PORT" jp "$S" "$NS" "$SVCPORT.nodePort}"
check_eq "Service has 2 ready endpoints"       2  ready_endpoints
check_eq "curl $NODE_IP:$NODE_PORT returns 200"     200 \
  curl -s -o /dev/null -w '%{http_code}' --max-time 5 "http://$NODE_IP:$NODE_PORT"

checks_done
