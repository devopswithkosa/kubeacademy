# Check start order and ship some logs

Native sidecars start **in order, before** the app containers. Compare the start times:

```bash
POD=$(kubectl -n sidecar-lab get pod -l app=web -o name | head -1)
kubectl -n sidecar-lab get $POD -o jsonpath='{range .status.initContainerStatuses[*]}{.name}{"  "}{.state.running.startedAt}{"\n"}{end}{range .status.containerStatuses[*]}{.name}{"  "}{.state.running.startedAt}{"\n"}{end}'
```

So the shipper is already tailing when nginx writes its first line — nothing is lost at startup.
(Add a `startupProbe` to a sidecar and the kubelet even waits for it to be *ready* first.)

Now send a few requests and read them from the **sidecar's** log:

```bash
kubectl -n sidecar-lab exec deploy/web -c web -- wget -qO- http://localhost/ >/dev/null
kubectl -n sidecar-lab logs deploy/web -c log-shipper
```

When you see `GET /` lines in the shipper's log, run `lab check`.

<!-- solution -->
```bash
for i in 1 2 3; do kubectl -n sidecar-lab exec deploy/web -c web -- wget -qO- http://localhost/ >/dev/null; done
kubectl -n sidecar-lab logs deploy/web -c log-shipper
```
