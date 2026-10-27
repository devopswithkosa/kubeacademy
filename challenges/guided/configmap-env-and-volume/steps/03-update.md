# Change the ConfigMap — what updates?

Change `GREETING` to `hola`, **without** restarting anything:

```bash
kubectl -n config-lab patch configmap app-config -p '{"data":{"GREETING":"hola"}}'
```

Now compare file and env var a few times over the next minute or two:

```bash
kubectl -n config-lab exec deploy/app -- sh -c 'echo "file: $(cat /etc/app/GREETING)  env: $GREETING"'
```

The **file** flips to `hola` after the kubelet's next sync (typically 30–90 seconds). The
**env var** stays `hello` forever — environment variables are fixed for the life of the
process.

When the file shows `hola` and the env var still shows `hello`, run `lab check`.

<!-- solution -->
```bash
kubectl -n config-lab patch configmap app-config -p '{"data":{"GREETING":"hola"}}'
```

Then just wait — don't restart the Pod yet.
