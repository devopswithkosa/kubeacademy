# Roll back

Pretend `1.27.3-alpine` is broken. Look at the history and roll back to **revision 2**:

```bash
helm -n helm-lab history web
helm -n helm-lab rollback web 2
helm -n helm-lab history web             # a NEW revision 4: "Rollback to 2"
kubectl -n helm-lab get deploy web -o wide
```

A rollback doesn't rewrite history — it creates a new revision with the old manifest and
values, so the audit trail stays intact. `helm rollback web` without a number goes back to the
previous revision. Useful upgrade flags in production: `--atomic` (roll back automatically if
the upgrade fails) and `--wait`.

Then run `lab check`.

<!-- solution -->
```bash
helm -n helm-lab rollback web 2
```
