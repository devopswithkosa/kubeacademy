The API server is a static Pod. Where does the kubelet read static Pod manifests from?
---
`crictl ps -a | grep apiserver` and `crictl logs <id>` show why it keeps exiting.
---
Look at the `--etcd-servers` flag in `/etc/kubernetes/manifests/kube-apiserver.yaml`.
