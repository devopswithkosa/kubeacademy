# ClusterIP: one stable virtual IP

Create a ClusterIP Service named **`web-clusterip`** for the `web` Deployment on port **80**.

```bash
kubectl -n svc-lab expose deployment web --name=web-clusterip --port=80
kubectl -n svc-lab get svc web-clusterip                 # note the CLUSTER-IP
kubectl -n svc-lab get endpointslices -l kubernetes.io/service-name=web-clusterip
```

Now resolve it from the client Pod and call it:

```bash
kubectl -n svc-lab exec client -- nslookup web-clusterip.svc-lab.svc.cluster.local
kubectl -n svc-lab exec client -- wget -qO- -T 3 http://web-clusterip
```

(Ignore a `Can't find ...: No answer` line — that is busybox's IPv6/AAAA query.)

DNS returns **one** address — the Service VIP, not a Pod. kube-proxy (here: Cilium) spreads
connections to that VIP across the 3 Pods. Clients never need to know Pod IPs, which change on
every restart.

Then run `lab check`.

<!-- solution -->
```bash
kubectl -n svc-lab expose deployment web --name=web-clusterip --port=80
```
