# Delete a Pod — identity and data survive

Delete `web-0` and watch what comes back:

```bash
kubectl -n sts-lab delete pod web-0
kubectl -n sts-lab get pods -w            # a new Pod named web-0 again
kubectl -n sts-lab exec web-0 -- cat /usr/share/nginx/html/index.html   # still "web-0"
```

The replacement gets the **same name**, the **same DNS name** and re-attaches the **same PVC**
`www-web-0`, so its data is still there. (Its IP may change — that's why clients use the DNS
name.) A Deployment would have created a randomly named Pod with an empty `emptyDir`.

With `local-path` the volume lives on one node, so `web-0` is always scheduled back to the node
that holds `www-web-0` (the PV has node affinity).

When the new `web-0` is Ready, run `lab check`.

<!-- solution -->
```bash
kubectl -n sts-lab delete pod web-0
```
