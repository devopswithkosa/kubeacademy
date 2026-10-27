# Drain the node

Try a plain drain first and read why it refuses:

```bash
kubectl drain {{WORKER}}
```

It complains about two kinds of Pods:

- **DaemonSet-managed** Pods (Cilium, kube-proxy, ...) — they are *meant* to run on every node
  and would be recreated immediately, so you skip them with `--ignore-daemonsets`.
- Pods with **emptyDir** volumes (`cache`) — their scratch data is lost on eviction; you
  acknowledge that with `--delete-emptydir-data`.

(A bare Pod with no controller would need `--force`, because nothing would recreate it.)

Now drain for real and watch the Pods move:

```bash
kubectl drain {{WORKER}} --ignore-daemonsets --delete-emptydir-data
kubectl -n drain-lab get pods -o wide -w
```

When the drain finishes, run `lab check`.

<!-- solution -->
```bash
kubectl drain {{WORKER}} --ignore-daemonsets --delete-emptydir-data
```
