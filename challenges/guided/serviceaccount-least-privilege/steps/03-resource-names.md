# Narrow it to one ConfigMap

There's also a ConfigMap `db-config` holding a password, and `reporter` can read it. Restrict
`get` to **only** `app-config` with `resourceNames`:

```bash
kubectl -n rbac-lab create role configmap-reader --verb=get --resource=configmaps \
  --resource-name=app-config --dry-run=client -o yaml | kubectl apply -f -
```

(`list` and `watch` can't be limited by name, so they're dropped — an app that only needs one
object should `get` it.)

Test from **inside** the Pod with its mounted token:

```bash
kubectl -n rbac-lab exec deploy/reporter -- sh -c '
  T=/var/run/secrets/kubernetes.io/serviceaccount
  for cm in app-config db-config; do
    curl -s -o /dev/null -w "$cm: %{http_code}\n" --cacert $T/ca.crt \
      -H "Authorization: Bearer $(cat $T/token)" \
      https://kubernetes.default.svc/api/v1/namespaces/rbac-lab/configmaps/$cm
  done'
# app-config: 200
# db-config: 403
```

Takeaways: one SA per app, namespaced Roles, `resourceNames` where possible, never bind
workloads to `cluster-admin`, and check with `auth can-i` before and after every change.
(Secrets belong in Secrets, of course — with the same RBAC discipline.)

<!-- solution -->
```bash
kubectl -n rbac-lab apply -f - <<'YAML'
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: configmap-reader
rules:
- apiGroups: [""]
  resources: ["configmaps"]
  resourceNames: ["app-config"]
  verbs: ["get"]
YAML
```
