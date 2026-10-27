# Solution

```bash
kubectl create clusterrole {{ROLE}} --verb=create \
  --resource=deployments,statefulsets,daemonsets

kubectl -n {{NS}} create serviceaccount {{SA}}

kubectl -n {{NS}} create rolebinding {{BINDING}} \
  --clusterrole={{ROLE}} --serviceaccount={{NS}}:{{SA}}
```

Verify:

```bash
kubectl auth can-i create deployments -n {{NS}} --as=system:serviceaccount:{{NS}}:{{SA}}   # yes
kubectl auth can-i create deployments -n default --as=system:serviceaccount:{{NS}}:{{SA}}  # no
kubectl auth can-i delete deployments -n {{NS}} --as=system:serviceaccount:{{NS}}:{{SA}}   # no
```

**Why:** a ClusterRole is a reusable, cluster-wide definition of permissions. Binding it with a
**RoleBinding** grants those permissions only inside that RoleBinding's namespace; a
ClusterRoleBinding would grant them in every namespace. `kubectl create clusterrole` puts the
three resources under the `apps` API group automatically.

Docs: https://kubernetes.io/docs/reference/access-authn-authz/rbac/#rolebinding-and-clusterrolebinding
