# Attach an ephemeral debug container

First prove there's no shell:

```bash
kubectl -n debug-lab exec app -- sh
# exec: "sh": executable file not found in $PATH
```

Now add an **ephemeral container** from `busybox:1.36` that **targets** the `app` container:

```bash
kubectl -n debug-lab debug -it app --image=busybox:1.36 --target=app -- sh
```

Inside the debug shell:

```sh
ps                    # PID 1 is /pause — you share the app container's process namespace
ls /proc/1/root/      # the app container's filesystem, seen through /proc
ip addr               # the Pod's IP — you share the app's network namespace
exit
```

`--target` is what lets you see the app's processes; without it you'd only share the network.
Ephemeral containers can't be removed or restarted — they stay in the Pod spec (stopped) until
the Pod is deleted. That's fine: they're for investigation, not for running workloads.

```bash
kubectl -n debug-lab get pod app -o jsonpath='{.spec.ephemeralContainers}' ; echo
```

Then run `lab check`.

<!-- solution -->
```bash
kubectl -n debug-lab debug -it app --image=busybox:1.36 --target=app -- sh
```

Without an interactive session: `kubectl -n debug-lab debug app --image=busybox:1.36 --target=app -- sleep 600`
