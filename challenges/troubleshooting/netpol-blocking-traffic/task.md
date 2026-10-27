# Task

**Ticket #6640 — {{SITE}} team:** "Since the security team rolled out network policies, our
frontend shows *upstream timed out*. The Deployment `{{FRONTEND}}` (namespace `{{FRONT_NS}}`)
can't reach the backend Service `{{BACKEND}}` in namespace `{{BACK_NS}}` on port 80 any more:"

```bash
kubectl -n {{FRONT_NS}} exec deploy/{{FRONTEND}} -- curl -s -m 5 http://{{BACKEND}}.{{BACK_NS}}
```

1. Find out what blocks the traffic.
2. Fix it with the **smallest possible change to the existing NetworkPolicy `{{POLICY}}`**
   in `{{BACK_NS}}` — don't delete it, don't add other policies, don't change the
   Deployments or their labels.
3. `{{FRONTEND}}` must get an HTTP 200 from `http://{{BACKEND}}.{{BACK_NS}}`. Everything else
   must stay blocked: other Pods in `{{FRONT_NS}}`, Pods in other namespaces, and any port
   other than TCP 80.
