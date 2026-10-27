`kubectl label node {{WORKER}} {{LABEL_KEY}}={{LABEL_VAL}}`, then check with `kubectl get nodes -L {{LABEL_KEY}}`.
---
The rule goes under `spec.template.spec.affinity.nodeAffinity.requiredDuringSchedulingIgnoredDuringExecution.nodeSelectorTerms[].matchExpressions[]` — `kubectl explain deploy.spec.template.spec.affinity.nodeAffinity` shows the fields.
---
Use `key: {{LABEL_KEY}}`, `operator: In`, `values: [{{LABEL_VAL}}]`. Editing the template rolls out new Pods; `kubectl get pods -o wide` should show only {{WORKER}}.
