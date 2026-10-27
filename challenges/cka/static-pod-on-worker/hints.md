Static Pods are files the kubelet reads from a folder on its own node, not objects you create
with `kubectl apply`.
---
On `{{WORKER}}`: `grep staticPodPath /var/lib/kubelet/config.yaml` shows the folder (on kubeadm
nodes it is `/etc/kubernetes/manifests`).
---
Generate the manifest on `{{CONTROLPLANE}}` with
`kubectl run {{POD}} -n {{NS}} --image={{IMAGE}} --dry-run=client -o yaml`, then write it into
that folder on `{{WORKER}}`. The kubelet picks it up within ~20 seconds.
