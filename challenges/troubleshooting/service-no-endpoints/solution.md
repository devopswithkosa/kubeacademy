# Solution

```bash
kubectl -n {{NS}} get svc,endpointslices
# {{APP}} ... ENDPOINTS <none>  (the EndpointSlice has no endpoints)
kubectl -n {{NS}} describe svc {{APP}}      # Selector: app={{BAD_APP}}, TargetPort: {{BAD_PORT}}
kubectl -n {{NS}} get pods --show-labels    # app={{APP}},tier={{TIER}}
```

Two things are wrong with the Service:

- the selector `app={{BAD_APP}}` matches no Pod (the Pods are labelled `app={{APP}}`);
- `targetPort: {{BAD_PORT}}` — nginx in the Pods listens on **80**.

Fix both in the Service:

```bash
kubectl -n {{NS}} patch svc {{APP}} --type=json -p='[
  {"op":"replace","path":"/spec/selector","value":{"app":"{{APP}}","tier":"{{TIER}}"}},
  {"op":"replace","path":"/spec/ports/0/targetPort","value":80}]'
```

(or `kubectl -n {{NS}} edit svc {{APP}}`). Verify:

```bash
kubectl -n {{NS}} get endpointslices -l kubernetes.io/service-name={{APP}}
kubectl -n {{NS}} run tmp --rm -it --restart=Never --image=curlimages/curl:8.10.1 -- \
  curl -s -o /dev/null -w '%{http_code}\n' http://{{APP}}.{{NS}}
```

**Why:** a Service only gets endpoints for Ready Pods whose labels match **all** of its
selector, and it forwards to `targetPort` on those Pods. An empty endpoint list is the
classic symptom of a selector mismatch; a wrong `targetPort` gives endpoints but refused
connections. Always check `kubectl get endpointslices` first.

Docs: https://kubernetes.io/docs/concepts/services-networking/service/#defining-a-service
