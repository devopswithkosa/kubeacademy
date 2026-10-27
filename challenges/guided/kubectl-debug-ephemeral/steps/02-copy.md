# Debug a copy instead of the original

Sometimes you want to experiment freely — change the command, add tools — without touching
the Pod that serves traffic. `--copy-to` creates a **new Pod** that is a copy of the original
plus your debug container:

```bash
kubectl -n debug-lab debug app -it --copy-to=app-debug --image=busybox:1.36 --share-processes -- sh
```

Inside, `ps` shows `/pause` from the copied app container (thanks to `--share-processes`,
which sets `shareProcessNamespace: true` on the copy). Type `exit` when done — the copy keeps
existing until you delete it.

```bash
kubectl -n debug-lab get pods        # app (untouched) and app-debug
```

Copies are also how you debug a **CrashLoopBackOff**: `--copy-to=x --container=app -- sh`
replaces the crashing command with a shell so you can look around.

Then run `lab check`.

<!-- solution -->
```bash
kubectl -n debug-lab debug app -it --copy-to=app-debug --image=busybox:1.36 --share-processes -- sh
```
