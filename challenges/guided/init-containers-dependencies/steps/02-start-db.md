# Bring up the dependency

Create the "database" — a Deployment `db` (`httpd:2.4-alpine`) and a Service `db` on port 80:

```bash
kubectl -n init-lab create deployment db --image=httpd:2.4-alpine
kubectl -n init-lab expose deployment db --port=80
kubectl -n init-lab get pods -w
```

As soon as `http://db` answers, the init container exits 0, the app container starts, and the
rollout completes — no restarts, no back-off delay. Init containers run **in order**, each to
completion, and must be idempotent: they run again whenever the Pod is recreated.

<!-- solution -->
```bash
kubectl -n init-lab create deployment db --image=httpd:2.4-alpine
kubectl -n init-lab expose deployment db --port=80
```
