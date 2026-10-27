# Solution

1. Key and CSR:

```bash
cd ~
openssl genrsa -out {{KUSER}}.key 2048
openssl req -new -key {{KUSER}}.key -subj "/CN={{KUSER}}" -out {{KUSER}}.csr
```

2. The CertificateSigningRequest:

```bash
cat <<EOF | kubectl apply -f -
apiVersion: certificates.k8s.io/v1
kind: CertificateSigningRequest
metadata:
  name: {{KUSER}}
spec:
  request: $(base64 -w0 < {{KUSER}}.csr)
  signerName: kubernetes.io/kube-apiserver-client
  expirationSeconds: 86400
  usages:
  - client auth
EOF
```

3. Approve and fetch the certificate:

```bash
kubectl certificate approve {{KUSER}}
kubectl get csr {{KUSER}} -o jsonpath='{.status.certificate}' | base64 -d > {{KUSER}}.crt
```

4. The kubeconfig:

```bash
SERVER=$(kubectl config view --minify -o jsonpath='{.clusters[0].cluster.server}')
kubectl config set-cluster kubernetes --server="$SERVER" \
  --certificate-authority=/etc/kubernetes/pki/ca.crt --embed-certs=true \
  --kubeconfig={{KUBECONFIG_FILE}}
kubectl config set-credentials {{KUSER}} --client-key={{KUSER}}.key \
  --client-certificate={{KUSER}}.crt --embed-certs=true --kubeconfig={{KUBECONFIG_FILE}}
kubectl config set-context {{KUSER}} --cluster=kubernetes --user={{KUSER}} \
  --namespace={{NS}} --kubeconfig={{KUBECONFIG_FILE}}
kubectl config use-context {{KUSER}} --kubeconfig={{KUBECONFIG_FILE}}
```

5. RBAC, then test:

```bash
kubectl -n {{NS}} create role {{ROLE}} --verb=get,list --resource=pods
kubectl -n {{NS}} create rolebinding {{ROLE}}-{{KUSER}} --role={{ROLE}} --user={{KUSER}}

kubectl --kubeconfig ~/{{KUBECONFIG_FILE}} -n {{NS}} get pods      # works
kubectl --kubeconfig ~/{{KUBECONFIG_FILE}} -n {{NS}} get secrets   # Forbidden
```

**Why:** Kubernetes has no user objects. A client certificate signed by the cluster CA *is* the
identity: the CN becomes the username (and O fields become groups). The
`kubernetes.io/kube-apiserver-client` signer issues exactly such certificates once the CSR is
approved. Authentication only proves who the user is: RBAC still grants nothing until a
Role and RoleBinding say so.

Docs: https://kubernetes.io/docs/reference/access-authn-authz/certificate-signing-requests/#normal-user
