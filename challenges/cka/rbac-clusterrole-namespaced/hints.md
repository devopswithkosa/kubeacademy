A ClusterRole is only a set of rules; *where* it applies depends on the binding type.
---
`kubectl create clusterrole {{ROLE}} --verb=create --resource=deployments,statefulsets,daemonsets`
---
A **RoleBinding** (not a ClusterRoleBinding) can reference a ClusterRole and grants its rules only in
the RoleBinding's namespace: `kubectl -n {{NS}} create rolebinding {{BINDING}} --clusterrole={{ROLE}} --serviceaccount={{NS}}:{{SA}}`
