# Uninstall

Remove the release and everything it created:

```bash
helm -n helm-lab uninstall web
helm -n helm-lab list                    # empty
kubectl -n helm-lab get all              # gone
```

Helm deletes exactly the objects in the release's manifest — another reason to create them
through Helm only. (Exceptions: CRDs from a chart's `crds/` folder and resources annotated
`helm.sh/resource-policy: keep` are left in place. `--keep-history` keeps the revision Secrets
so you could still inspect or roll back.)

Takeaways: `install` → `upgrade` (`-f`/`--set`, mind `--reuse-values`) → `history` →
`rollback` → `uninstall`, and never hand-edit what Helm manages.

Then run `lab check`.

<!-- solution -->
```bash
helm -n helm-lab uninstall web
```
