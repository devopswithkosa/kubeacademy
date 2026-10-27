# Solution

```bash
kubectl -n {{NS}} get pods
# {{DEPLOY}}-...   0/1   Pending
kubectl -n {{NS}} describe pod -l app={{DEPLOY}} | grep -A5 Events
# 0/2 nodes are available: 1 node(s) didn't match Pod's node affinity/selector, ...
kubectl -n {{NS}} get deploy {{DEPLOY}} -o jsonpath='{.spec.template.spec.nodeSelector}'
# {"{{LABEL_KEY}}":"{{LABEL_VALUE}}"}
kubectl get nodes --show-labels | grep {{LABEL_KEY}}    # nothing
```

The Deployment may not be changed, so give the node the label the Pods ask for:

```bash
kubectl label node {{WORKER}} {{LABEL_KEY}}={{LABEL_VALUE}}
kubectl -n {{NS}} get pods -o wide        # Running on {{WORKER}}
```

**Why:** a `nodeSelector` is a hard requirement — the scheduler only considers nodes whose
labels contain every key/value pair. No node had `{{LABEL_KEY}}={{LABEL_VALUE}}`, so the Pods stayed
Pending. The scheduler retries Pending Pods automatically once a node changes, so no restart
is needed after labelling.

Docs: https://kubernetes.io/docs/concepts/scheduling-eviction/assign-pod-node/#nodeselector
