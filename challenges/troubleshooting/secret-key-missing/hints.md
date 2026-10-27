`kubectl -n {{NS}} describe pod <pod>` — the Events at the bottom say exactly what the kubelet
couldn't find.
---
Compare the key the Deployment asks for (`kubectl -n {{NS}} get deploy {{APP}} -o yaml | grep -A3 secretKeyRef`)
with the keys in the Secret (`kubectl -n {{NS}} describe secret {{SECRET}}`). Look closely.
---
`kubectl -n {{NS}} patch secret {{SECRET}} -p '{"stringData":{"{{SKEY}}":"{{SVALUE}}"}}'`
