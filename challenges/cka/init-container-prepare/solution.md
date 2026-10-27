# Solution

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: {{APP}}
  namespace: {{NS}}
spec:
  initContainers:
  - name: {{INIT_NAME}}
    image: busybox:1.36
    command: ["sh", "-c", "echo '{{CONTENT}}' > /work/index.html"]
    volumeMounts:
    - name: content
      mountPath: /work
  containers:
  - name: nginx
    image: nginx:1.27-alpine
    ports:
    - containerPort: 80
    volumeMounts:
    - name: content
      mountPath: {{WEB_ROOT}}
  volumes:
  - name: content
    emptyDir: {}
```

```bash
kubectl apply -f pod.yaml
kubectl -n {{NS}} get pod {{APP}}                  # Init:0/1 -> PodInitializing -> Running
kubectl -n {{NS}} logs {{APP}} -c {{INIT_NAME}}
curl http://$(kubectl -n {{NS}} get pod {{APP}} -o jsonpath='{.status.podIP}')/
```

**Why:** init containers run to completion, one after another, before any regular container
starts; if one fails, the kubelet restarts it and the Pod stays in `Init`. An `emptyDir` lives as
long as the Pod and is shared by every container that mounts it, so whatever the init container
writes is there when nginx starts. Mounting it over `{{WEB_ROOT}}` hides the image's default
page and serves the prepared file instead.

Docs: https://kubernetes.io/docs/concepts/workloads/pods/init-containers/
