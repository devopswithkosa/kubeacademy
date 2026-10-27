# Consume the ConfigMap as environment variables

Load every key of `app-config` as an environment variable with **envFrom**:

```bash
kubectl -n config-lab edit deployment app
kubectl -n config-lab rollout status deployment app
kubectl -n config-lab exec deploy/app -- printenv GREETING
```

`envFrom` is convenient for many keys; `env[].valueFrom.configMapKeyRef` picks single keys
(and lets you rename them). Either way the values are copied into the process environment at
start-up.

<!-- solution -->
```yaml
      containers:
      - name: app
        envFrom:
        - configMapRef:
            name: app-config
```

Or imperatively (this creates individual `env` entries, which works just as well):

```bash
kubectl -n config-lab set env deployment/app --from=configmap/app-config
```
