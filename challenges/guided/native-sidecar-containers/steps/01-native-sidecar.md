# Add a log shipper as a native sidecar

nginx writes `/var/log/nginx/access.log` into the shared `logs` volume. Add a shipper that
streams that file to its own stdout (a real shipper would send it to Loki/Elasticsearch).

Add it to the `web` Deployment as a **native sidecar** — under `initContainers`, not `containers`:

- name `log-shipper`, image `busybox:1.36`
- `restartPolicy: Always`  ← this is what makes an init container a sidecar
- command `sh -c 'tail -F /var/log/nginx/access.log'`
- mount the `logs` volume at `/var/log/nginx`

```bash
kubectl -n sidecar-lab edit deployment web
kubectl -n sidecar-lab get pods      # READY shows 2/2: the sidecar counts
```

Without `restartPolicy: Always` the init container would have to *exit* before nginx starts —
`tail -F` never exits, so the Pod would hang in `Init:0/1` forever.

<!-- solution -->
```yaml
    spec:
      initContainers:
      - name: log-shipper
        image: busybox:1.36
        restartPolicy: Always
        command: ["sh", "-c", "tail -F /var/log/nginx/access.log"]
        volumeMounts:
        - name: logs
          mountPath: /var/log/nginx
      containers:
      - name: web
        ...
```

`initContainers` sits at the same level as `containers` (under `spec.template.spec`).
