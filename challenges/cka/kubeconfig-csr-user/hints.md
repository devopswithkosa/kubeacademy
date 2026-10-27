`openssl genrsa -out ~/{{KUSER}}.key 2048` and `openssl req -new -key ~/{{KUSER}}.key -subj "/CN={{KUSER}}" -out ~/{{KUSER}}.csr`.
---
The CertificateSigningRequest takes the CSR base64-encoded on one line in `spec.request`
(`base64 -w0 < ~/{{KUSER}}.csr`). Then `kubectl certificate approve {{KUSER}}` and read
`.status.certificate` (base64 again).
---
Build the kubeconfig with `kubectl config set-cluster / set-credentials / set-context / use-context`,
all with `--kubeconfig ~/{{KUBECONFIG_FILE}}`. The server URL is in `/etc/kubernetes/admin.conf`, the CA in `/etc/kubernetes/pki/ca.crt`.
