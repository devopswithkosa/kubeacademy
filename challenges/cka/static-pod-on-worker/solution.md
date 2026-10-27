# Solution

Generate the manifest on the control plane:

```bash
kubectl run {{POD}} -n {{NS}} --image={{IMAGE}} --dry-run=client -o yaml > {{POD}}.yaml
```

Find the static Pod folder on the worker and copy the file there:

```bash
ssh {{WORKER}} grep staticPodPath /var/lib/kubelet/config.yaml
# staticPodPath: /etc/kubernetes/manifests

scp {{POD}}.yaml {{WORKER}}:/etc/kubernetes/manifests/
```

Check the mirror Pod:

```bash
kubectl -n {{NS}} get pod {{POD}}-{{WORKER}} -o wide
```

**Why:** the kubelet watches its `staticPodPath` and runs every Pod manifest it finds there
without asking the scheduler or the API server. To make such Pods visible, it creates a read-only
**mirror Pod** in the API, named `<pod>-<node>`. Deleting the mirror Pod with `kubectl` does
nothing lasting; only removing the file stops the Pod. The namespace must exist, or the kubelet
can't create the mirror Pod.

Docs: https://kubernetes.io/docs/tasks/configure-pod-container/static-pod/
