#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

CALICO_OPERATOR=https://raw.githubusercontent.com/projectcalico/calico/v3.28.2/manifests/tigera-operator.yaml
FLANNEL=https://github.com/flannel-io/flannel/releases/download/v0.26.1/kube-flannel.yml
CP=$(ka_controlplane)
WORKER=$(ka_worker)

if ! kubectl -n kube-system get ds kube-proxy >/dev/null 2>&1; then
  echo "WARNING: no kube-proxy DaemonSet found. If Cilium was replacing kube-proxy, Services"
  echo "         will stop working once it is removed (Pod-to-Pod traffic is still testable)."
fi

echo "Removing the current CNI (Cilium) from the cluster..."
if command -v helm >/dev/null 2>&1 && helm -n kube-system status cilium >/dev/null 2>&1; then
  helm -n kube-system uninstall cilium --wait --timeout 180s >/dev/null 2>&1 || true
fi
kubectl -n kube-system delete ds cilium cilium-envoy --ignore-not-found >/dev/null 2>&1 || true
kubectl -n kube-system delete deploy cilium-operator --ignore-not-found >/dev/null 2>&1 || true
kubectl -n kube-system delete cm cilium-config --ignore-not-found >/dev/null 2>&1 || true
kubectl -n kube-system delete sa cilium cilium-operator cilium-envoy --ignore-not-found >/dev/null 2>&1 || true
kubectl delete clusterrole cilium cilium-operator --ignore-not-found >/dev/null 2>&1 || true
kubectl delete clusterrolebinding cilium cilium-operator --ignore-not-found >/dev/null 2>&1 || true
kubectl delete namespace cilium --ignore-not-found --wait=false >/dev/null 2>&1 || true

# A previous attempt at this lab may have left Calico or Flannel behind: start from scratch.
if kubectl get ns tigera-operator >/dev/null 2>&1; then
  echo "Removing a previous Calico install..."
  kubectl delete installations.operator.tigera.io --all --timeout=120s >/dev/null 2>&1 || true
  kubectl delete apiservers.operator.tigera.io --all --timeout=60s >/dev/null 2>&1 || true
  kubectl delete -f "$CALICO_OPERATOR" --ignore-not-found --timeout=120s >/dev/null 2>&1 || true
fi
if kubectl get ns kube-flannel >/dev/null 2>&1; then
  echo "Removing a previous Flannel install..."
  kubectl delete -f "$FLANNEL" --ignore-not-found --timeout=120s >/dev/null 2>&1 || true
fi

echo "Removing CNI config files and interfaces on the nodes..."
NODE_CLEAN='
  rm -f /etc/cni/net.d/*cilium* /etc/cni/net.d/*calico* /etc/cni/net.d/*flannel* 2>/dev/null
  for link in cilium_vxlan cilium_host cilium_net vxlan.calico flannel.1 cni0; do
    ip link delete "$link" 2>/dev/null || true
  done
  if command -v iptables-save >/dev/null && iptables-save 2>/dev/null | grep -q CILIUM; then
    iptables-save | grep -v CILIUM | iptables-restore || true
  fi
  true
'
for node in $(printf '%s\n' "$CP" "$WORKER" | sort -u); do
  on_node "$node" "$NODE_CLEAN" || echo "WARNING: could not clean up node $node"
done

# CoreDNS gets new Pods that wait for a network - the candidate sees the broken state.
kubectl -n kube-system rollout restart deploy coredns >/dev/null 2>&1 || true

echo
echo "Cilium removed. Pods that need a network will stay in ContainerCreating until a CNI is installed."
echo "Remember: restart your Killercoda session after this lab."
