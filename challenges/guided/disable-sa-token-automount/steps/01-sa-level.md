# Turn it off on the ServiceAccount

See the token in the `web` Pod:

```bash
kubectl -n automount-lab exec deploy/web -- ls /var/run/secrets/kubernetes.io/serviceaccount
# ca.crt  namespace  token
```

Disable automount on the ServiceAccount `web`, then restart the Deployment — the setting is
applied when a Pod is **created**, running Pods keep their token:

```bash
kubectl -n automount-lab patch serviceaccount web -p '{"automountServiceAccountToken": false}'
kubectl -n automount-lab rollout restart deployment web
kubectl -n automount-lab rollout status deployment web
kubectl -n automount-lab exec deploy/web -- ls /var/run/secrets/kubernetes.io/serviceaccount
# ls: ... No such file or directory
```

<!-- solution -->
```bash
kubectl -n automount-lab patch serviceaccount web -p '{"automountServiceAccountToken": false}'
kubectl -n automount-lab rollout restart deployment web
```
