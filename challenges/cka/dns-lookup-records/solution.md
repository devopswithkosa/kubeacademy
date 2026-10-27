# Solution

```bash
kubectl -n {{NS}} get svc {{SVC}}                  # CLUSTER-IP
kubectl -n {{NS}} get pod {{POD}} -o wide          # IP, e.g. 10.0.1.23

kubectl -n {{NS}} run dns-test --image=busybox:1.36 --restart=Never -- sleep 3600
kubectl -n {{NS}} wait --for=condition=Ready pod/dns-test

kubectl -n {{NS}} exec dns-test -- nslookup {{SVC}}.{{NS}}.svc.cluster.local > {{SVC_FILE}}
kubectl -n {{NS}} exec dns-test -- nslookup 10-0-1-23.{{NS}}.pod.cluster.local > {{POD_FILE}}
cat {{SVC_FILE}} {{POD_FILE}}

kubectl -n {{NS}} delete pod dns-test
```

Expected output (service):

```
Server:    10.96.0.10
Address:   10.96.0.10:53

Name:   {{SVC}}.{{NS}}.svc.cluster.local
Address: <ClusterIP of {{SVC}}>
```

**Why:** CoreDNS creates `<service>.<namespace>.svc.<cluster-domain>` for every Service, which
resolves to the ClusterIP (or to the Pod IPs for a headless Service). Pods get
`<ip-with-dashes>.<namespace>.pod.<cluster-domain>`, an A record that answers with the IP the
name was built from. The cluster domain is `cluster.local` unless the kubelet was configured
otherwise (`kubectl -n kube-system get cm coredns -o yaml`). Running `kubectl exec` (or
`kubectl run --rm -i`) from the host puts the output on the host, where the redirect writes it.

Docs: https://kubernetes.io/docs/concepts/services-networking/dns-pod-service/
