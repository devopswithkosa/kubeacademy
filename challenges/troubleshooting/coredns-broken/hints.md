The CoreDNS Pods are Running, so look at their configuration rather than their health: `kubectl -n kube-system get configmap coredns -o yaml`.
---
Which zone does the `kubernetes` plugin line serve? Compare it with the cluster domain (`clusterDomain` in `/var/lib/kubelet/config.yaml`, or the search line in a Pod's `/etc/resolv.conf`).
---
Change `kubernetes {{BAD_ZONE}} ...` back to `kubernetes cluster.local ...` in the ConfigMap, then `kubectl -n kube-system rollout restart deployment coredns`.
