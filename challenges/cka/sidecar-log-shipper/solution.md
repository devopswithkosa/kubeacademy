# Solution

The `{{MAIN}}` container already writes to an `emptyDir` volume called `logs` at `/var/log`, so the
sidecar only needs to mount the same volume. Add the container with a JSON patch (or
`kubectl -n {{NS}} edit deploy {{APP}}`):

```bash
kubectl -n {{NS}} get deploy {{APP}} -o jsonpath='{.spec.template.spec.volumes}{"\n"}'

kubectl -n {{NS}} patch deploy {{APP}} --type=json -p='[
  {"op":"add","path":"/spec/template/spec/containers/-","value":{
    "name":"{{SIDECAR}}","image":"busybox:stable",
    "command":["/bin/sh","-c","tail -F {{LOGFILE}}"],
    "volumeMounts":[{"name":"logs","mountPath":"/var/log"}]}}]'

kubectl -n {{NS}} rollout status deploy {{APP}}
kubectl -n {{NS}} logs deploy/{{APP}} -c {{SIDECAR}}
```

The same container in YAML, if you prefer `kubectl edit`:

```yaml
      - name: {{SIDECAR}}
        image: busybox:stable
        command: ["/bin/sh", "-c", "tail -F {{LOGFILE}}"]
        volumeMounts:
        - name: logs
          mountPath: /var/log
```

A **native sidecar** (Kubernetes 1.29+) is also accepted: put the same container under
`initContainers` with `restartPolicy: Always`. It starts before the app container and is
stopped after it.

**Why:** containers in a Pod share volumes, not filesystems. Both containers must mount the same
volume for the sidecar to see the file. `tail -F` (capital F) keeps following the file by name
even if it doesn't exist yet or gets rotated; `-f` would give up. Anything a container writes to
stdout is what `kubectl logs` shows, which is why this pattern works for log shipping.

Docs: https://kubernetes.io/docs/concepts/workloads/pods/sidecar-containers/
