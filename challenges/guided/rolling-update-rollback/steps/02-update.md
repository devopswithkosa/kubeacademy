# Roll out a new version — and record why

Update the image to `nginx:1.27-alpine` and record a **change-cause** so the revision history
tells you what each revision was:

```bash
kubectl -n rollout-lab set image deployment/web web=nginx:1.27-alpine
kubectl -n rollout-lab annotate deployment/web kubernetes.io/change-cause="upgrade to nginx 1.27" --overwrite
kubectl -n rollout-lab rollout status deployment/web
kubectl -n rollout-lab rollout history deployment/web
```

While it runs, `kubectl -n rollout-lab get pods -w` shows at most 5 Pods and never fewer than 4
Ready. The `CHANGE-CAUSE` column of `rollout history` comes from that annotation (the old
`--record` flag is deprecated; in GitOps setups the commit message plays this role).

<!-- solution -->
```bash
kubectl -n rollout-lab set image deployment/web web=nginx:1.27-alpine
kubectl -n rollout-lab annotate deployment/web kubernetes.io/change-cause="upgrade to nginx 1.27" --overwrite
```
