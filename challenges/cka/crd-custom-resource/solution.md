# Solution

Find out what the CRD defines:

```bash
kubectl api-resources --api-group=ops.kubeacademy.io
kubectl explain backup.spec
```

Create the resource:

```bash
kubectl apply -f - <<EOF
apiVersion: ops.kubeacademy.io/v1
kind: Backup
metadata:
  name: {{NAME}}
  namespace: {{NS}}
spec:
  schedule: "{{SCHEDULE}}"
  retention: {{RETENTION}}
EOF
```

List them all:

```bash
kubectl get backups -A > {{OUTFILE}}
cat {{OUTFILE}}
```

**Why:** a CustomResourceDefinition adds a new REST resource to the API server. Its objects behave
like built-in ones: `kubectl get/apply/delete/explain` work, they are namespaced (or not) as the
CRD says, and the API server validates them against the CRD's OpenAPI schema. That's why a
quoted `retention` would be rejected and the cron string has to be quoted in YAML.

Docs: https://kubernetes.io/docs/tasks/extend-kubernetes/custom-resources/custom-resource-definitions/
