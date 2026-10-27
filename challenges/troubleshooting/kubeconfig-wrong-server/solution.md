# Solution

1. Diagnose:

```bash
kubectl get nodes
# The connection to the server 172.30.1.2:{{BAD_PORT}} was refused
kubectl config view                                   # server: https://<ip>:{{BAD_PORT}}
grep secure-port /etc/kubernetes/manifests/kube-apiserver.yaml   # 6443
ss -tlnp | grep kube-apiserver                        # listening on 6443
```

2. Fix the port, then try again — a second error shows up:

```bash
kubectl config set-cluster kubernetes --server=https://<ip>:6443
kubectl get nodes
# x509: certificate signed by unknown authority
```

The embedded `certificate-authority-data` is not the cluster CA (it's the front-proxy CA).
Embed the real one:

```bash
kubectl config set-cluster kubernetes \
  --certificate-authority=/etc/kubernetes/pki/ca.crt --embed-certs=true
kubectl get nodes                                     # works again
kubectl auth can-i '*' '*' --all-namespaces           # yes
```

(Use the cluster name from `kubectl config get-clusters`. Restoring the file from the
untouched `/etc/kubernetes/admin.conf` — `cp /etc/kubernetes/admin.conf ~/.kube/config` — is
also a valid fix.)

**Why:** a kubeconfig has three parts: the *cluster* (server URL + the CA used to verify the
API server's certificate), the *user* (client certificate or token) and a *context* that ties
them together. A wrong port means nothing answers; a wrong CA means kubectl refuses the API
server's certificate. Both are client-side problems — the certificates in
`/etc/kubernetes/pki` are fine, so regenerating them would only break other components.

Docs: https://kubernetes.io/docs/concepts/configuration/organize-cluster-access-kubeconfig/
