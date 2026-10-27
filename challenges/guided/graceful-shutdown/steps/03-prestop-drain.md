# preStop: give load balancers time to drain

Even a perfect SIGTERM handler has a race: endpoint removal and SIGTERM happen in parallel, so
for a moment nodes and ingress controllers may still send new requests to a Pod that is
already shutting down. The standard fix is a short **preStop** sleep: the Pod keeps serving
while the rest of the cluster learns it is going away, and only *then* receives the stop
signal.

Add a `preStop` hook to the `web` container that sleeps **5 seconds**:

```bash
kubectl -n shutdown-lab edit deployment web
```

Try it out: in one terminal watch the endpoints, in another delete a Pod.

```bash
kubectl -n shutdown-lab get endpointslices -l kubernetes.io/service-name=web -w
kubectl -n shutdown-lab delete pod <one-web-pod>
```

The endpoint flips to `ready: false` (terminating) immediately, but nginx keeps running for 5
more seconds before it stops. The official nginx image already sets `STOPSIGNAL SIGQUIT`, which
makes nginx finish in-flight requests instead of dropping them.

When the rollout has finished, run `lab check`.

Takeaways:

- handle **SIGTERM** (and be PID 1) — otherwise you always wait the full grace period
- **terminationGracePeriodSeconds** > preStop time + worst-case cleanup
- a short **preStop sleep** covers the endpoint-propagation race

<!-- solution -->
```yaml
        lifecycle:
          preStop:
            exec:
              command: ["sh", "-c", "sleep 5"]
```

Place it under `containers[0]`. On Kubernetes 1.30+ the built-in sleep action works too and
needs no `sleep` binary in the image:

```yaml
        lifecycle:
          preStop:
            sleep:
              seconds: 5
```
