# Task

A new developer, **`{{KUSER}}`**, needs read access to the Pods in namespace `{{NS}}`. Users are
authenticated with client certificates signed by the cluster CA.

1. With `openssl`, create a private key **`~/{{KUSER}}.key`** and a certificate signing request
   **`~/{{KUSER}}.csr`** with the common name (CN) **`{{KUSER}}`**.
2. Create a Kubernetes CertificateSigningRequest named **`{{KUSER}}`** for it, with signer
   **`kubernetes.io/kube-apiserver-client`** and usage **`client auth`**.
3. Approve it and save the issued certificate to **`~/{{KUSER}}.crt`**.
4. Create the kubeconfig file **`~/{{KUBECONFIG_FILE}}`** that contains this cluster, the user
   `{{KUSER}}` (key and certificate) and a context named **`{{KUSER}}`**, which must be the
   current context.
5. In namespace `{{NS}}`, create a Role **`{{ROLE}}`** allowing `get` and `list` on Pods, and bind
   it to the user `{{KUSER}}`.

`kubectl --kubeconfig ~/{{KUBECONFIG_FILE}} -n {{NS}} get pods` must work; listing Secrets must not.

Docs: Reference → API Access Control → Certificates and Certificate Signing Requests → Normal user
