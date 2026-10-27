# Solution

```bash
kubectl -n {{NS}} get pod {{POD}} -o jsonpath='{.spec.containers[*].name}'   # proxy {{CONTAINER}}
kubectl -n {{NS}} logs {{POD}} -c {{CONTAINER}}
kubectl -n {{NS}} logs {{POD}} -c {{CONTAINER}} | grep '{{MARKER}}' > {{FILE}}
cat {{FILE}}
```

**Why:** `kubectl logs` returns the stdout/stderr the kubelet captured for **one** container.
In a multi-container Pod it uses the default container (the first one, or the one named in the
`kubectl.kubernetes.io/default-container` annotation) unless you pass `-c` — here that is the
`proxy` sidecar, which has its own `{{MARKER}}` line. `grep` without `-i` keeps it
case-sensitive, so lines that merely mention "error" are left out.

Docs: https://kubernetes.io/docs/reference/kubectl/generated/kubectl_logs/
