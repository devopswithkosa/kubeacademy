# Solution

1. Save the current expiry of the `apiserver` certificate:

```bash
mkdir -p "$(dirname {{OUTFILE}})"
kubeadm certs check-expiration | grep '^apiserver ' > {{OUTFILE}}
cat {{OUTFILE}}
# apiserver   Oct 25, 2027 09:12 UTC   364d   ca   no
```

2. Renew only that certificate:

```bash
kubeadm certs renew apiserver
openssl x509 -in /etc/kubernetes/pki/apiserver.crt -noout -dates
```

3. Restart the API server so it loads the new file:

```bash
mv /etc/kubernetes/manifests/kube-apiserver.yaml /etc/kubernetes/
watch crictl ps --name kube-apiserver      # wait until it is gone
mv /etc/kubernetes/kube-apiserver.yaml /etc/kubernetes/manifests/
kubectl get --raw /readyz                  # wait for "ok"
```

4. Confirm the served certificate is the new one:

```bash
echo | openssl s_client -connect 127.0.0.1:6443 2>/dev/null | openssl x509 -noout -serial -enddate
openssl x509 -in /etc/kubernetes/pki/apiserver.crt -noout -serial -enddate
```

**Why:** `kubeadm certs renew` signs a fresh certificate with the cluster CA (same names and SANs,
new serial, new one-year validity) and writes it to `/etc/kubernetes/pki/`. kubeadm does not restart
anything: the control plane components run as static Pods and have to be restarted to be sure they
use the new file. `kubeadm upgrade` renews all certificates as a side effect, which is why clusters
that are upgraded regularly rarely hit expiry.

Docs: https://kubernetes.io/docs/tasks/administer-cluster/kubeadm/kubeadm-certs/#manual-certificate-renewal
