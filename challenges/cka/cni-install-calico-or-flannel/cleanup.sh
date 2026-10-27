#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

# Remove any probe namespaces the grader left behind.
kubectl delete ns -l ka-probe=cni --ignore-not-found --wait=false >/dev/null 2>&1 || true
kubectl delete ns np-test --ignore-not-found --wait=false >/dev/null 2>&1 || true

# The CNI you installed is deliberately left in place: removing it would leave the
# cluster with no Pod network at all, and the original Cilium setup can't be rebuilt here.
echo "This lab replaced the cluster's CNI (Cilium) and it cannot be restored automatically."
echo "Please restart your Killercoda session to get a clean cluster before other labs."
true
