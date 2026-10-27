# Grant only what the app needs

`reporter` reads ConfigMaps — nothing else. Create:

- a **Role** in `rbac-lab` allowing `get`, `list`, `watch` on `configmaps`
- a **RoleBinding** binding it to the SA `reporter`

Names are up to you (e.g. `configmap-reader` / `reporter-configmap-reader`).

```bash
kubectl -n rbac-lab create role configmap-reader --verb=get,list,watch --resource=configmaps
kubectl -n rbac-lab create rolebinding reporter-configmap-reader \
  --role=configmap-reader --serviceaccount=rbac-lab:reporter
```

Verify — impersonating the SA, without touching the app:

```bash
SA=system:serviceaccount:rbac-lab:reporter
kubectl -n rbac-lab auth can-i list configmaps --as=$SA     # yes
kubectl -n rbac-lab auth can-i delete configmaps --as=$SA   # no
kubectl -n rbac-lab auth can-i get secrets --as=$SA         # no
kubectl -n default  auth can-i get configmaps --as=$SA      # no — a Role is namespaced
kubectl -n rbac-lab auth can-i --list --as=$SA
```

<!-- solution -->
```bash
kubectl -n rbac-lab create role configmap-reader --verb=get,list,watch --resource=configmaps
kubectl -n rbac-lab create rolebinding reporter-configmap-reader \
  --role=configmap-reader --serviceaccount=rbac-lab:reporter
```
