A Service FQDN is `<service>.<namespace>.svc.cluster.local`. A Pod record is `<a-b-c-d>.<namespace>.pod.cluster.local`, where a.b.c.d is the Pod IP.
---
Start a helper Pod: `kubectl -n {{NS}} run dns-test --image=busybox:1.36 --restart=Never -- sleep 3600`. `kubectl -n {{NS}} get pod {{POD}} -o wide` shows the IP to convert.
---
Redirect on the host: `kubectl -n {{NS}} exec dns-test -- nslookup {{SVC}}.{{NS}}.svc.cluster.local > {{SVC_FILE}}`.
