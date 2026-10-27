# Solution

```bash
kubectl -n {{NS}} exec dns-client -- nslookup kubernetes.default.svc.cluster.local
# ** server can't find kubernetes.default.svc.cluster.local: NXDOMAIN
kubectl -n {{NS}} exec dns-client -- cat /etc/resolv.conf    # nameserver 10.96.0.10, search ...cluster.local
kubectl -n kube-system get pods -l k8s-app=kube-dns              # Running and Ready — so it's config
kubectl -n kube-system get configmap coredns -o yaml
#   kubernetes {{BAD_ZONE}} in-addr.arpa ip6.arpa {
```

The `kubernetes` plugin serves the zone `{{BAD_ZONE}}` instead of the cluster domain
`cluster.local`, so CoreDNS forwards `*.cluster.local` upstream, which answers NXDOMAIN.
Fix the zone and restart CoreDNS:

```bash
kubectl -n kube-system edit configmap coredns        # kubernetes cluster.local in-addr.arpa ip6.arpa {
kubectl -n kube-system rollout restart deployment coredns
kubectl -n kube-system rollout status deployment coredns
kubectl -n {{NS}} exec dns-client -- nslookup kubernetes.default.svc.cluster.local
# Name:    kubernetes.default.svc.cluster.local
# Address: 10.96.0.1
```

(The `reload` plugin would also pick up the change by itself, but only after the ConfigMap
volume syncs — up to a minute or two. A restart is faster.)

**Why:** CoreDNS answers Service names only for the zones listed on the `kubernetes` plugin
line. That zone must match the kubelet's `clusterDomain` (in `/var/lib/kubelet/config.yaml`),
which is also what Pods get as their search domain. Anything not in the plugin's zones goes
to `forward`, i.e. the node's upstream resolvers.

Docs: https://kubernetes.io/docs/tasks/administer-cluster/dns-debugging-resolution/
