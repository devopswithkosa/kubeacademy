Read the error message carefully. `connection refused` is about *where* kubectl connects;
`x509: certificate signed by unknown authority` is about *whom* it trusts. There may be more
than one problem.
---
Compare `kubectl config view --raw` with a known-good kubeconfig:
`kubectl --kubeconfig /etc/kubernetes/admin.conf get nodes` still works. The API server
listens on the port in `/etc/kubernetes/manifests/kube-apiserver.yaml` (`--secure-port`).
---
`kubectl config set-cluster <cluster> --server=https://<ip>:6443 --certificate-authority=/etc/kubernetes/pki/ca.crt --embed-certs=true`
fixes both fields in `~/.kube/config` without touching any certificate.
