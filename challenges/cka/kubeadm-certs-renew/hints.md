`kubeadm certs` has a subcommand that prints a table of every certificate and its expiry date.
---
`kubeadm certs check-expiration | grep '^apiserver '` gives exactly the one line. Then
`kubeadm certs renew apiserver`.
---
kubeadm only rewrites the file in `/etc/kubernetes/pki/`. Restart the static Pod: move
`/etc/kubernetes/manifests/kube-apiserver.yaml` out of the folder, wait until `crictl ps` no longer
shows it, and move it back.
