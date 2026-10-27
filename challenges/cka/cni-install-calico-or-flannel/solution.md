# Solution

**The trick:** Flannel only provides Pod-to-Pod connectivity — it does **not** enforce
NetworkPolicy. Requirement 3 rules it out, so install **Calico**.

1. Install the Tigera operator (use `create`, the CRDs are too big for `apply`'s annotation):

```bash
kubectl create -f https://raw.githubusercontent.com/projectcalico/calico/v3.28.2/manifests/tigera-operator.yaml
kubectl -n tigera-operator rollout status deploy tigera-operator
```

2. Find the cluster's Pod CIDR and put it into Calico's custom resources:

```bash
kubectl -n kube-system get cm kubeadm-config -o yaml | grep podSubnet
curl -sLO https://raw.githubusercontent.com/projectcalico/calico/v3.28.2/manifests/custom-resources.yaml
sed -i 's#cidr: 192.168.0.0/16#cidr: <podSubnet>#' custom-resources.yaml   # skip if it already matches
kubectl create -f custom-resources.yaml
```

3. Wait for Calico, then make sure the Pods that were stuck pick up the new network:

```bash
watch kubectl get tigerastatus                 # calico + apiserver AVAILABLE=True
kubectl -n calico-system get pods -o wide
kubectl get nodes
kubectl -n kube-system rollout restart deploy coredns
kubectl -n kube-system rollout status deploy coredns
```

4. Optional self-test of policy enforcement:

```bash
kubectl create ns np-test
kubectl -n np-test run web --image=nginx:1.27-alpine
kubectl -n np-test run client --image=curlimages/curl:8.10.1 --command -- sleep 3600
kubectl -n np-test wait --for=condition=Ready pod --all
IP=$(kubectl -n np-test get pod web -o jsonpath='{.status.podIP}')
kubectl -n np-test exec client -- curl -s -m 3 $IP >/dev/null && echo reachable
kubectl -n np-test apply -f - <<'EOF'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: {name: deny-all}
spec: {podSelector: {}, policyTypes: [Ingress]}
EOF
kubectl -n np-test exec client -- curl -s -m 3 $IP || echo blocked
kubectl delete ns np-test
```

**Why:** a CNI plugin wires Pods into the network; NetworkPolicy objects are just API
objects until the plugin implements them. Calico programs policy on every node (iptables/eBPF),
Flannel only builds an overlay. Pods created before the CNI existed (like CoreDNS) may
need to be recreated so they get an interface from the new plugin.

Docs: https://kubernetes.io/docs/concepts/services-networking/network-policies/#prerequisites
and https://docs.tigera.io/calico/3.28/getting-started/kubernetes/quickstart
