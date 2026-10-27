# Why this matters

Every Pod gets an identity — a ServiceAccount — and by default it's the namespace's `default`
SA, shared by every app there. Grant that one permission "to make it work" and every Pod in the
namespace inherits it. The classic disaster is a `ClusterRoleBinding` to `cluster-admin`: one
compromised Pod owns the whole cluster.

Least privilege for workloads means:

1. **one ServiceAccount per app**
2. a namespaced **Role** with only the verbs and resources the app uses
3. a **RoleBinding** (not a ClusterRoleBinding) to that SA
4. verify with `kubectl auth can-i --as=system:serviceaccount:<ns>:<sa>`

Everything happens in the `rbac-lab` namespace. Deployment `reporter` reads the ConfigMap
`app-config` from the API. Someone "fixed" its permissions with ClusterRoleBinding
`rbac-lab-reporter-admin`, which gives the namespace's **default** SA `cluster-admin`.
