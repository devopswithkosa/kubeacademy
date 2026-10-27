# Two containers, one volume

Create a Pod named **`shared`** in `emptydir-lab` with an `emptyDir` volume **`html`** and two
containers:

- **`writer`** — `busybox:1.36`, mounts `html` at `/data`, runs
  `while true; do date > /data/index.html; sleep 5; done`
- **`web`** — `nginx:1.27-alpine`, mounts `html` at **`/usr/share/nginx/html`**

```bash
kubectl -n emptydir-lab get pod shared                      # 2/2 Running
kubectl -n emptydir-lab exec shared -c web -- wget -qO- http://localhost
sleep 5; kubectl -n emptydir-lab exec shared -c web -- wget -qO- http://localhost   # time moved on
```

nginx serves a file that only the `writer` container produces — the volume is the contract
between them. Use `-c <container>` whenever a Pod has more than one container.

Then run `lab check`.

<!-- solution -->
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: shared
  namespace: emptydir-lab
spec:
  volumes:
  - name: html
    emptyDir: {}
  containers:
  - name: writer
    image: busybox:1.36
    command: ["sh", "-c", "while true; do date > /data/index.html; sleep 5; done"]
    volumeMounts:
    - name: html
      mountPath: /data
  - name: web
    image: nginx:1.27-alpine
    volumeMounts:
    - name: html
      mountPath: /usr/share/nginx/html
```
