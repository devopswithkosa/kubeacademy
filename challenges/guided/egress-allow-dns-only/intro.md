# Why this matters

Ingress policies stop attackers getting *in*; **egress** policies stop a compromised Pod from
calling *out* — exfiltrating data, downloading tools, or pivoting to other services. The
pattern is the same: default deny, then allow exactly what's needed.

The trap: "deny all egress" also blocks **DNS**. Every connection by name starts with a UDP
(and sometimes TCP) query to CoreDNS on port 53 in `kube-system`, so the first thing every
egress policy set needs is a DNS rule.

Namespace `egress-lab`:

- Deployment `client` (busybox, `app=client`) — the workload we lock down
- Deployment + Service `backend` (nginx, `app=backend`) — client may talk to it
- Deployment + Service `other` (nginx, `app=other`) — client must not

Right now everything works:

```bash
kubectl -n egress-lab exec deploy/client -- nslookup backend.egress-lab.svc.cluster.local
kubectl -n egress-lab exec deploy/client -- wget -qO- -T 3 http://backend | head -4
kubectl -n egress-lab exec deploy/client -- wget -qO- -T 3 http://other | head -4
```
