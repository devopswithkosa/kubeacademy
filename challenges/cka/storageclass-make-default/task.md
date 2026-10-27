# Task

New PersistentVolumeClaims should get a StorageClass that waits for the Pod before it
provisions a volume.

1. Create a StorageClass named **`{{SC_NAME}}`** with provisioner **`rancher.io/local-path`** and
   `volumeBindingMode` **`WaitForFirstConsumer`**. Do **not** make it the default when you
   create it.
2. Then **patch** `{{SC_NAME}}` so that it becomes the default StorageClass.
3. Make sure `{{SC_NAME}}` is the **only** default StorageClass in the cluster.

Do not modify or delete any existing Deployments, PersistentVolumeClaims or StorageClasses
other than changing their default flag.

Docs: Concepts → Storage → Storage Classes / Tasks → Change the default StorageClass
