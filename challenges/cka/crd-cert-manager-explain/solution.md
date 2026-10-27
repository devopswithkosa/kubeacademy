# Solution

```bash
kubectl get crd | grep cert-manager.io > ~/{{CRDS_FILE}}
# any format works, e.g. full YAML of just those CRDs:
# kubectl get $(kubectl get crd -o name | grep cert-manager.io) -o yaml > ~/{{CRDS_FILE}}
cat ~/{{CRDS_FILE}}

kubectl explain certificate.spec.{{FIELD}} > ~/{{DOC_FILE}}
cat ~/{{DOC_FILE}}
```

If more than one API group had a `Certificate` kind you would qualify it:
`kubectl explain certificates.cert-manager.io.spec.{{FIELD}}` (or add `--api-version=cert-manager.io/v1`).

**Why:** a CRD publishes an OpenAPI schema, and `kubectl explain` reads that schema from the API
server — so custom resources get the same built-in documentation as core objects. `kubectl get
crd` lists every CRD by its full `<plural>.<group>` name, which is why filtering on the group
`cert-manager.io` catches them all.

Docs: https://kubernetes.io/docs/reference/kubectl/generated/kubectl_explain/
