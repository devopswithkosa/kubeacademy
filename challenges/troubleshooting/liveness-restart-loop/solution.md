# Solution

```bash
kubectl -n {{NS}} get pods                       # RESTARTS keeps increasing
kubectl -n {{NS}} describe pod -l app={{DEPLOY}} | grep -A12 Events
# Liveness probe failed: Get "http://10.0.1.23:{{WRONG_PORT}}/": dial tcp ...:{{WRONG_PORT}}: connect: connection refused
# Container {{DEPLOY}} failed liveness probe, will be restarted
kubectl -n {{NS}} get deploy {{DEPLOY}} -o jsonpath='{.spec.template.spec.containers[0].livenessProbe}'
```

The probe checks port {{WRONG_PORT}}, but nginx listens on 80. Point the probe at the right port:

```bash
kubectl -n {{NS}} patch deploy {{DEPLOY}} --type=json -p='[
  {"op":"replace","path":"/spec/template/spec/containers/0/livenessProbe/httpGet/port","value":80}]'
kubectl -n {{NS}} rollout status deploy {{DEPLOY}}
kubectl -n {{NS}} get pods -w                     # RESTARTS stays 0
```

**Why:** the kubelet runs the liveness probe and **kills and restarts** the container after
`failureThreshold` consecutive failures (here 2 × 5s after a 5s delay). The application
itself was fine, which is why its logs looked normal — the only evidence is in the Pod
events. Deleting the probe would hide the symptom but lose automatic recovery from real
hangs.

Docs: https://kubernetes.io/docs/tasks/configure-pod-container/configure-liveness-readiness-startup-probes/
