# Remove one environment cleanly

Because every object of an overlay is generated from the same files, you can remove exactly
that environment — nothing more:

```bash
kubectl delete -k ~/kustomize-lab/overlays/dev
kubectl -n kustomize-lab get deploy,svc,cm        # only prod-* (and old hashed ConfigMaps) remain
```

Takeaways:

- one **base**, thin **overlays** with only the differences (`namePrefix`, `labels`,
  `replicas`, `images`, generators, patches)
- add environment labels **with selectors** when overlays share a namespace
- generated ConfigMaps/Secrets get **hash suffixes**, so config changes roll out on their own
- `kubectl kustomize` to preview, `apply -k` / `delete -k` to act — keep overlays in Git

Then run `lab check`.

<!-- solution -->
```bash
kubectl delete -k ~/kustomize-lab/overlays/dev
```
