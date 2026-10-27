# Watch Pods without resources get rejected

Restart the Deployment so it has to create new Pods:

```bash
kubectl -n quota-lab rollout restart deployment shop
kubectl -n quota-lab get pods                  # no new Pods appear
kubectl -n quota-lab get events --field-selector reason=FailedCreate
```

The ReplicaSet can't create Pods: *"failed quota: team-quota: must specify limits.cpu…"*.
The API server refuses them, so there is no Pending Pod to `describe` — the error lives in the
ReplicaSet's **events**. This is the #1 "my Deployment does nothing" surprise after adding a quota.

The old Pods keep serving because the rolling update never removes a Pod before its replacement
is available. Try a bare Pod too:

```bash
kubectl -n quota-lab run test --image=nginx:1.27-alpine     # Error from server (Forbidden)
```

Once you've seen the `FailedCreate` event, run `lab check`.

<!-- solution -->
```bash
kubectl -n quota-lab rollout restart deployment shop
kubectl -n quota-lab get events --field-selector reason=FailedCreate
```
