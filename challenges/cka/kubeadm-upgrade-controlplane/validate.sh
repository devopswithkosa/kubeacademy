#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

CP=$(ka_controlplane)
RE="^v${TO_MINOR//./\\.}\.[0-9]+$"

kubectl_client_version() {
  command kubectl version --client -o json 2>/dev/null |
    sed -n 's/.*"gitVersion": *"\([^"]*\)".*/\1/p' | head -1
}
apiserver_version() {
  kubectl -n kube-system get pods -l component=kube-apiserver \
    -o jsonpath='{.items[0].spec.containers[0].image}' 2>/dev/null | sed 's/.*://'
}
kubelet_version() { jp "node/$CP" "" '{.status.nodeInfo.kubeletVersion}'; }
kubelet_upgraded() { [[ "$(kubelet_version)" =~ $RE ]]; }

check_match "kubeadm is v$TO_MINOR.x"                        "$RE"  kubeadm version -o short
check_match "kube-apiserver runs v$TO_MINOR.x"               "$RE"  apiserver_version
check_match "$CP reports kubelet v$TO_MINOR.x"               "$RE"  kubelet_version
check_match "kubectl is v$TO_MINOR.x"                        "$RE"  kubectl_client_version
check_sh    "$CP is Ready and schedulable after the upgrade" '
  kubelet_upgraded &&
  [[ "$(jp "node/$CP" "" "{.status.conditions[?(@.type==\"Ready\")].status}")" == True ]] &&
  [[ "$(jp "node/$CP" "" "{.spec.unschedulable}")" != true ]]
'

guard_sh "$(ka_worker) was not upgraded" '
  w=$(ka_worker); [[ "$w" == "$CP" ]] || ! [[ "$(jp "node/$w" "" "{.status.nodeInfo.kubeletVersion}")" =~ $RE ]]
'

checks_done
