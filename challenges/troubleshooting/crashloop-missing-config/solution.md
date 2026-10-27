# Solution

```bash
kubectl -n {{NS}} get pods
kubectl -n {{NS}} logs deploy/{{DEPLOY}} --previous
# cat: can't open '{{MOUNT}}/{{CONF_FILE}}': No such file or directory
kubectl -n {{NS}} get cm {{CM}} -o yaml   # key is {{CM_KEY}}, not {{CONF_FILE}}
```

Either fix works:

**A — map the key to the expected file name** (no ConfigMap change):

```bash
kubectl -n {{NS}} patch deploy {{DEPLOY}} --type=json -p='[
  {"op":"add","path":"/spec/template/spec/volumes/0/configMap/items",
   "value":[{"key":"{{CM_KEY}}","path":"{{CONF_FILE}}"}]}]'
```

**B — rename the key in the ConfigMap**, then restart the Pods (a ConfigMap edit alone
doesn't restart a crash-looping container fast enough):

```bash
kubectl -n {{NS}} edit cm {{CM}}      # {{CM_KEY}} -> {{CONF_FILE}}
kubectl -n {{NS}} rollout restart deploy {{DEPLOY}}
```

```bash
kubectl -n {{NS}} rollout status deploy {{DEPLOY}}
```

**Why:** a ConfigMap mounted as a volume creates one file per key. The process looked for a
file name that didn't exist, exited with status 1, and the kubelet backed off restarting it.

Docs: https://kubernetes.io/docs/concepts/configuration/configmap/#using-configmaps-as-files-from-a-pod
