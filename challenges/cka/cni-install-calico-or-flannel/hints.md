Read the requirements again before you pick. Which of the two plugins actually *enforces* NetworkPolicy on its own?
---
Calico is installed in two parts: `kubectl create -f tigera-operator.yaml`, then a `custom-resources.yaml` with an `Installation` whose IP pool CIDR matches the cluster's Pod CIDR.
---
The Pod CIDR is in the kubeadm config: `kubectl -n kube-system get cm kubeadm-config -o yaml | grep podSubnet`. Fix the `cidr:` in `custom-resources.yaml`, apply it, then watch `kubectl get tigerastatus` and `kubectl -n calico-system get pods`.
