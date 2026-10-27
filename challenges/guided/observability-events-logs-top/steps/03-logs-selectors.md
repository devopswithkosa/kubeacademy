# logs -c, -l, --since, --prefix

The `web` Deployment has **two** Pods with **two** containers each: `nginx` and a `logger`
sidecar. Pick exactly the stream you need:

```bash
kubectl -n obs-lab logs deploy/web                       # picks ONE pod and the default container
kubectl -n obs-lab logs deploy/web -c logger --tail=5    # one container by name
kubectl -n obs-lab logs -l app=web -c logger --since=30s --prefix   # all pods, last 30s, labelled
kubectl -n obs-lab logs -l app=web --all-containers --since=1m --prefix | head
```

- `-c` chooses the container (otherwise kubectl uses the default one and says so)
- `-l` reads from every Pod matching a label (up to `--max-log-requests`, default 5)
- `--since` / `--tail` keep the output relevant; `--prefix` tells you which Pod said what
- `-f` follows live

Save the **logger** output of **all** `web` Pods from the last minute, with prefixes, to
**`~/obs-web-logs.txt`**.

Then run `lab check`.

<!-- solution -->
```bash
kubectl -n obs-lab logs -l app=web -c logger --since=1m --prefix > ~/obs-web-logs.txt
```
