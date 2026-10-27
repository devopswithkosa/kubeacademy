Copy the PV and PVC examples from the docs page "Configure a Pod to Use a PersistentVolume for Storage" and change names, size, class and path.
---
The PVC must set `storageClassName: {{SC_NAME}}` too — otherwise the default StorageClass is filled in and the claim never binds to `{{PV}}`.
---
Check `kubectl get pv,pvc -A` (both Bound), then `kubectl -n {{NS}} exec {{POD}} -- sh -c 'echo {{FILE_TEXT}} > {{MOUNT}}/{{FILE_NAME}}'`.
