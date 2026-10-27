# Handle SIGTERM

First feel the problem. Delete the worker Pod and time it:

```bash
time kubectl -n shutdown-lab delete pod -l app=worker
```

It takes ~30 seconds. PID 1 in a container gets no default signal handlers from the kernel, so
a shell that doesn't `trap` SIGTERM simply ignores it — the kubelet waits out the whole grace
period and then SIGKILLs it. No cleanup ever runs.

Change the worker's command so it **traps TERM**, cleans up and exits:

```bash
kubectl -n shutdown-lab edit deployment worker
```

```yaml
        command: ["sh", "-c", "trap 'echo SIGTERM received, finishing job...; sleep 3; echo bye; exit 0' TERM; echo working; while true; do sleep 1; done"]
```

Then delete the new Pod again while following its logs in a second terminal
(`kubectl -n shutdown-lab logs -f deploy/worker`): it now exits in ~4 seconds and you can see
the cleanup message. In real apps this is your framework's shutdown hook — make sure it's wired
up, and that your entrypoint `exec`s the app so it really is PID 1.

When the rollout has finished, run `lab check`.

<!-- solution -->
```bash
kubectl -n shutdown-lab patch deploy worker --type=json -p='[{"op":"replace","path":"/spec/template/spec/containers/0/command","value":["sh","-c","trap '"'"'echo SIGTERM received, finishing job...; sleep 3; echo bye; exit 0'"'"' TERM; echo working; while true; do sleep 1; done"]}]'
```

(Or paste the `command:` line above with `kubectl edit`.)
