`kubectl -n {{BACK_NS}} get networkpolicy` and `kubectl -n {{BACK_NS}} describe networkpolicy {{POLICY}}`.
Which sources and which ports does it allow?
---
Compare the policy with reality: `kubectl -n {{FRONT_NS}} get pods --show-labels`,
`kubectl get ns {{FRONT_NS}} --show-labels`, and the port the backend container listens on
(`kubectl -n {{BACK_NS}} get pod -o wide`, `kubectl -n {{BACK_NS}} get svc {{BACKEND}}`).
---
Keep the `namespaceSelector` and `podSelector` in the **same** `from` entry (AND) and fix only
the value that doesn't match: `kubectl -n {{BACK_NS}} edit networkpolicy {{POLICY}}`.
