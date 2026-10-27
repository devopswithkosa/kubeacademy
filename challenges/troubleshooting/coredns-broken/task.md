# Task

**Ticket #5034 — all application teams:** "Since a change to cluster DNS last night, our
apps fail with *could not resolve host* when they call other Services, e.g.
`kubernetes.default.svc.cluster.local`. Pod-to-Pod traffic by IP still works."

The Pod `dns-client` in namespace `{{NS}}` reproduces the problem:

```bash
kubectl -n {{NS}} exec dns-client -- nslookup kubernetes.default.svc.cluster.local
```

1. Find out why Service names no longer resolve.
2. Fix cluster DNS so the cluster domain **`cluster.local`** resolves again.
3. The CoreDNS Pods must be Running and Ready, and the command above must return the
   ClusterIP of the `kubernetes` Service.
