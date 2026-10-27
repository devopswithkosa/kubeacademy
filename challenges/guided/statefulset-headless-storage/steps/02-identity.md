# Stable identity and per-Pod DNS

Each Pod has its **own** volume. Write a different page into each one:

```bash
kubectl -n sts-lab exec web-0 -- sh -c 'echo web-0 > /usr/share/nginx/html/index.html'
kubectl -n sts-lab exec web-1 -- sh -c 'echo web-1 > /usr/share/nginx/html/index.html'
```

The headless Service gives every Pod a DNS name `<pod>.<service>.<namespace>.svc.cluster.local`.
Call one Pod from the other by name:

```bash
kubectl -n sts-lab exec web-1 -- wget -qO- http://web-0.web      # web-0
kubectl -n sts-lab exec web-0 -- wget -qO- http://web-1.web      # web-1
kubectl -n sts-lab exec web-0 -- nslookup web.sts-lab.svc.cluster.local   # both Pod IPs
```

This is how cluster members find each other ("my peers are `db-0.db`, `db-1.db`, ...") without
any service discovery system.

Then run `lab check`.

<!-- solution -->
```bash
kubectl -n sts-lab exec web-0 -- sh -c 'echo web-0 > /usr/share/nginx/html/index.html'
kubectl -n sts-lab exec web-1 -- sh -c 'echo web-1 > /usr/share/nginx/html/index.html'
```
