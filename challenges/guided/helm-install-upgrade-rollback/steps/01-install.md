# Install a release

Install the chart as a release named **`web`** in the `helm-lab` namespace:

```bash
helm install web ~/helm-lab/web -n helm-lab
helm -n helm-lab list                    # REVISION 1, STATUS deployed
helm -n helm-lab status web
kubectl -n helm-lab get deploy,svc,pods
```

The release name feeds into the object names (here `web`). Helm stores each revision as a
Secret (`sh.helm.release.v1.web.v1`) in the release namespace — that's its history.

```bash
kubectl -n helm-lab get secrets -l owner=helm
```

Then run `lab check`.

<!-- solution -->
```bash
helm install web ~/helm-lab/web -n helm-lab
```
