Deployments don't create Pods themselves: the Deployment *controller* creates a ReplicaSet, and
the ReplicaSet *controller* creates Pods. Where do those controllers run?
---
`kubectl -n kube-system get pods` — look at `kube-controller-manager-{{CONTROLPLANE}}`, then
`describe` and `logs` it (or `crictl ps -a | grep controller` + `crictl logs <id>`).
---
It is a static Pod: check `/etc/kubernetes/manifests/kube-controller-manager.yaml` for
`{{BROKEN_TEXT}}` and compare with what actually exists (`ls /etc/kubernetes/`).
