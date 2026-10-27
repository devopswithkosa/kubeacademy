# Task

**Ticket #7021 — platform on-call:** "Since someone 'cleaned up' the admin kubeconfig on
`{{CONTROLPLANE}}`, every `kubectl` command run as root fails, for example
`kubectl get nodes`. The cluster itself is fine: workloads keep running and the kubelets
report Ready."

1. Find out why `kubectl` can't talk to the cluster using root's default kubeconfig
   **`~/.kube/config`**.
2. Fix **`~/.kube/config`** so that `kubectl get nodes` works again, with the same admin
   rights as before.
3. Constraints:
   - do **not** regenerate or modify any certificate or key in `/etc/kubernetes/pki/`
   - do **not** modify `/etc/kubernetes/admin.conf`
   - do **not** disable TLS verification (`insecure-skip-tls-verify`)

> Until you have fixed it, the plain `kubectl` command won't work.
