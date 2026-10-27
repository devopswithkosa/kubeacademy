# Mount the Secret as files

Change the `app` Deployment:

1. **remove** the `DB_PASSWORD` env var
2. mount the Secret `db-creds` as a volume at **/etc/db**, read-only

```bash
kubectl -n secrets-lab edit deployment app
kubectl -n secrets-lab rollout status deployment app
kubectl -n secrets-lab exec deploy/app -- ls -l /etc/db/
kubectl -n secrets-lab exec deploy/app -- cat /etc/db/password; echo
kubectl -n secrets-lab exec deploy/app -- env | grep DB_     # nothing
```

The app now reads `/etc/db/password` when it needs it. `/etc/db` is a tmpfs, so the secret
never touches the node's disk, and when you rotate the Secret the files are updated in place.

<!-- solution -->
```yaml
    spec:
      containers:
      - name: app
        # env: (removed)
        volumeMounts:
        - name: db
          mountPath: /etc/db
          readOnly: true
      volumes:
      - name: db
        secret:
          secretName: db-creds
```

Or as a JSON patch:

```bash
kubectl -n secrets-lab patch deployment app --type=json -p='[
  {"op":"remove","path":"/spec/template/spec/containers/0/env"},
  {"op":"add","path":"/spec/template/spec/volumes","value":[{"name":"db","secret":{"secretName":"db-creds"}}]},
  {"op":"add","path":"/spec/template/spec/containers/0/volumeMounts","value":[{"name":"db","mountPath":"/etc/db","readOnly":true}]}]'
```
