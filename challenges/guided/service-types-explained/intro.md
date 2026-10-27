# Why this matters

A Service gives a changing set of Pods one stable name — but *how* it does that depends on its
type, and picking the wrong one is a common mistake:

- **ClusterIP** (default): one virtual IP, load-balanced, reachable only inside the cluster.
  DNS returns that single VIP.
- **NodePort**: a ClusterIP *plus* a port (30000-32767) opened on every node, so traffic from
  outside the cluster can get in. Use it sparingly; it is wide open on every node.
- **Headless** (`clusterIP: None`): no VIP and no load balancing. DNS returns the **Pod IPs**
  directly, so clients (or StatefulSets) can address individual Pods.

Everything in this lab happens in the `svc-lab` namespace. A Deployment `web` (3 nginx Pods,
label `app=web`) and a client Pod `client` (busybox, for `nslookup` and `wget`) are running.
