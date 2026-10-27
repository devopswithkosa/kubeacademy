# Task

cert-manager's CustomResourceDefinitions have been installed in this cluster. Before writing any
`Certificate` objects, the security team wants some reference material.

1. Save a list of **all cert-manager CRDs** to `~/{{CRDS_FILE}}`.
   Any output format that `kubectl` supports is fine.
2. Using `kubectl`, extract the documentation for the `spec.{{FIELD}}` field of the
   `Certificate` custom resource and save it to `~/{{DOC_FILE}}`.

Docs: Reference → Command line tool (kubectl) → kubectl explain
