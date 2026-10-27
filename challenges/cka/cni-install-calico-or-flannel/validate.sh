#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

CP=$(ka_controlplane)
WORKER=$(ka_worker)
PROBE_NS="cni-probe-$$"

# Done once: Calico (operator or plain manifest) or Flannel DaemonSet with every Pod Ready.
cni_daemonset_ready() {
  local ref ns name desired ready
  for ref in calico-system/calico-node kube-system/calico-node kube-flannel/kube-flannel-ds kube-system/kube-flannel-ds; do
    ns=${ref%%/*}; name=${ref#*/}
    desired=$(jp "ds/$name" "$ns" '{.status.desiredNumberScheduled}')
    ready=$(jp "ds/$name" "$ns" '{.status.numberReady}')
    [[ -n "$desired" && "$desired" -gt 0 && "$desired" == "$ready" ]] && return 0
  done
  return 1
}

# --- Live test: two Pods on different nodes, then a deny-all policy ----------------------
BEFORE=fail
AFTER=open
cleanup_probe() { command kubectl delete ns "$PROBE_NS" --ignore-not-found --wait=false >/dev/null 2>&1; }
trap cleanup_probe EXIT

kubectl apply -f - >/dev/null 2>&1 <<YAML
apiVersion: v1
kind: Namespace
metadata:
  name: $PROBE_NS
  labels: {ka-probe: cni}
---
apiVersion: v1
kind: Pod
metadata:
  name: server
  namespace: $PROBE_NS
  labels: {app: server}
spec:
  nodeName: $WORKER
  tolerations: [{operator: Exists}]
  containers:
  - name: nginx
    image: nginx:1.27-alpine
---
apiVersion: v1
kind: Pod
metadata:
  name: client
  namespace: $PROBE_NS
spec:
  nodeName: $CP
  tolerations: [{operator: Exists}]
  containers:
  - name: curl
    image: curlimages/curl:8.10.1
    command: ["sh", "-c", "while true; do sleep 3600; done"]
YAML

if command kubectl -n "$PROBE_NS" wait --for=condition=Ready pod/server pod/client --timeout=90s >/dev/null 2>&1; then
  SERVER_IP=$(jp pod/server "$PROBE_NS" '{.status.podIP}')
  reach() {
    [[ "$(kubectl -n "$PROBE_NS" exec client -- curl -s -o /dev/null -w '%{http_code}' --max-time 3 "http://$SERVER_IP" 2>/dev/null)" == 200 ]]
  }
  for _ in 1 2 3 4; do reach && { BEFORE=ok; break; }; sleep 2; done

  if [[ "$BEFORE" == ok ]]; then
    kubectl apply -f - >/dev/null 2>&1 <<YAML
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: deny-all-ingress
  namespace: $PROBE_NS
spec:
  podSelector: {}
  policyTypes: [Ingress]
YAML
    # Policies take a moment to be programmed; require two failures in a row.
    for _ in 1 2 3 4 5 6 7 8; do
      if ! reach && ! reach; then AFTER=blocked; break; fi
      sleep 2
    done
  fi
fi

check_sh "Calico (tigera-operator) or Flannel is installed from its manifest" '
  kubectl -n tigera-operator get deploy tigera-operator ||
  kubectl -n kube-system get ds calico-node ||
  kubectl -n kube-flannel get ds kube-flannel-ds ||
  kubectl -n kube-system get ds kube-flannel-ds
'
check    "CNI Pods are Running and Ready on every node"   cni_daemonset_ready
check_sh "All nodes are Ready" '
  out=$(kubectl get nodes --no-headers) && [[ -n "$out" ]] &&
  [[ -z "$(awk "\$2 !~ /^Ready/" <<<"$out")" ]]
'
check_sh "CoreDNS is available" '
  want=$(jp deploy/coredns kube-system "{.spec.replicas}")
  [[ -n "$want" && "$(jp deploy/coredns kube-system "{.status.availableReplicas}")" == "$want" ]]
'
check_sh "A Pod on $CP can reach a Pod on $WORKER"  '[[ "$BEFORE" == ok ]]'
check_sh "A deny-all NetworkPolicy blocks that traffic" '[[ "$BEFORE" == ok && "$AFTER" == blocked ]]'

checks_done
