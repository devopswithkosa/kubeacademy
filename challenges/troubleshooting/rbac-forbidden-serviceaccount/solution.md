# Solution

```bash
kubectl -n {{NS}} logs deploy/{{RUNNER}} --tail=3
# ERROR: "message": "{{RESOURCE}} is forbidden: User \"system:serviceaccount:{{NS}}:{{SA}}\" cannot list resource \"{{RESOURCE}}\" ..."
kubectl -n {{NS}} get deploy {{RUNNER}} -o jsonpath='{.spec.template.spec.serviceAccountName}'   # {{SA}}
kubectl auth can-i list {{RESOURCE}} -n {{NS}} --as=system:serviceaccount:{{NS}}:{{SA}}          # no
kubectl -n {{NS}} get role,rolebinding                                                         # nothing
```

The ServiceAccount authenticates fine but has no permissions. Grant only what it needs:

```bash
kubectl -n {{NS}} create role {{ROLE}} --verb=get,list,watch --resource={{RESOURCE}}
kubectl -n {{NS}} create rolebinding {{BINDING}} --role={{ROLE}} --serviceaccount={{NS}}:{{SA}}
```

Verify:

```bash
kubectl auth can-i list {{RESOURCE}}   -n {{NS}}          --as=system:serviceaccount:{{NS}}:{{SA}}   # yes
kubectl auth can-i delete {{RESOURCE}} -n {{NS}}          --as=system:serviceaccount:{{NS}}:{{SA}}   # no
kubectl auth can-i list {{RESOURCE}}   -n kube-system     --as=system:serviceaccount:{{NS}}:{{SA}}   # no
kubectl -n {{NS}} logs deploy/{{RUNNER}} --tail=1                                         # OK: listed ...
```

**Why:** RBAC is deny-by-default — a ServiceAccount can only do what a (Cluster)Role bound to
it allows. A **Role** + **RoleBinding** keeps the grant inside one namespace; a ClusterRole
bound with a ClusterRoleBinding would expose {{RESOURCE}} in every namespace. No Pod restart
is needed: the API server evaluates RBAC on every request.

Docs: https://kubernetes.io/docs/reference/access-authn-authz/rbac/#role-and-clusterrole
