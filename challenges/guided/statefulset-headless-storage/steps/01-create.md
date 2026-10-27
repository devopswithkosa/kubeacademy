# Create the headless Service and the StatefulSet

Create in `sts-lab`:

1. A **headless** Service **`web`**: `clusterIP: None`, selector `app=web`, port 80.
2. A StatefulSet **`web`**:
   - `serviceName: web` (the headless Service — this is what gives Pods DNS names)
   - **2** replicas, image `nginx:1.27-alpine`, label `app=web`
   - a `volumeClaimTemplates` entry named **`www`**: `ReadWriteOnce`, **100Mi**, no
     storageClassName (use the default), mounted at `/usr/share/nginx/html`

Watch the ordered start: `web-1` is only created after `web-0` is Running and Ready.

```bash
kubectl -n sts-lab get pods -w
kubectl -n sts-lab get pvc          # www-web-0, www-web-1  — <template>-<pod>
```

Then run `lab check`.

<!-- solution -->
```yaml
apiVersion: v1
kind: Service
metadata:
  name: web
  namespace: sts-lab
spec:
  clusterIP: None
  selector:
    app: web
  ports:
  - port: 80
---
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: web
  namespace: sts-lab
spec:
  serviceName: web
  replicas: 2
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
    spec:
      containers:
      - name: nginx
        image: nginx:1.27-alpine
        ports:
        - containerPort: 80
        volumeMounts:
        - name: www
          mountPath: /usr/share/nginx/html
  volumeClaimTemplates:
  - metadata:
      name: www
    spec:
      accessModes: ["ReadWriteOnce"]
      resources:
        requests:
          storage: 100Mi
```
