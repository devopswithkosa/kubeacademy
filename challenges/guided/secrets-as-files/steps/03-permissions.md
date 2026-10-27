# Tighten file permissions

By default secret files are created with mode `0644` — readable by any user in the container.
Check:

```bash
kubectl -n secrets-lab exec deploy/app -- stat -L -c '%a %n' /etc/db/password
```

Set `defaultMode: 0400` on the secret volume so only the file owner can read it:

```bash
kubectl -n secrets-lab edit deployment app
kubectl -n secrets-lab rollout status deployment app
kubectl -n secrets-lab exec deploy/app -- stat -L -c '%a %n' /etc/db/password   # 400
```

Careful with the number format: in YAML, write `0400` (a leading zero means octal); in JSON
there is no octal, so you must write the decimal `256`. If your app runs as a non-root user,
combine this with `securityContext.fsGroup` (the group then gets read access) or
`runAsUser`, so the app can still read its own secret.

Takeaways:

- base64 ≠ encryption: protect Secrets with **RBAC** and **encryption at rest**
- mount secrets as **files**, not env vars
- restrict them with **defaultMode** (and `items:` to mount only the keys you need)

<!-- solution -->
```yaml
      volumes:
      - name: db
        secret:
          secretName: db-creds
          defaultMode: 0400
```

Or (JSON needs decimal 256 = octal 0400):

```bash
kubectl -n secrets-lab patch deployment app --type=json \
  -p='[{"op":"add","path":"/spec/template/spec/volumes/0/secret/defaultMode","value":256}]'
```
