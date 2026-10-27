# Solution

```bash
kubectl -n {{NS}} get pods                     # OOMKilled / CrashLoopBackOff, RESTARTS climbing
kubectl -n {{NS}} describe pod -l app={{DEPLOY}} | grep -A6 'Last State'
#   Last State:  Terminated
#     Reason:    OOMKilled
#     Exit Code: 137
kubectl -n {{NS}} get deploy {{DEPLOY}} -o jsonpath='{.spec.template.spec.containers[0].resources}'
# {"limits":{"memory":"{{OLD_LIMIT}}"},"requests":{"memory":"16Mi"}}
```

Each batch needs ~{{BATCH_MB}} MiB but the container may only use {{OLD_LIMIT}}. Raise the limit:

```bash
kubectl -n {{NS}} set resources deployment {{DEPLOY}} --limits=memory={{MIN_LIMIT}}
kubectl -n {{NS}} rollout status deployment {{DEPLOY}}
kubectl -n {{NS}} logs deploy/{{DEPLOY}} -f         # "batch done" every ~10s
```

(Raising the request too, e.g. `--requests=memory={{MIN_LIMIT}}`, is also fine and gives
better scheduling guarantees.)

**Why:** a memory **limit** is enforced by the kernel's cgroup. When the container goes
over it, the OOM killer kills it (exit code 137) and the kubelet reports `OOMKilled`, then
restarts it with back-off. Unlike CPU, memory can't be throttled — the only fixes are a
higher limit or a process that uses less memory.

Docs: https://kubernetes.io/docs/concepts/configuration/manage-resources-containers/#requests-and-limits
