# Why this matters

With **dynamic provisioning** you never create PersistentVolumes by hand: you ask for storage
with a **PersistentVolumeClaim**, and the **StorageClass**'s provisioner creates a matching
**PV** for you. Two StorageClass settings decide what happens and they surprise people often:

- **`volumeBindingMode`** — `Immediate` provisions right away; `WaitForFirstConsumer` waits
  until a Pod uses the claim, so the volume is created on a node the Pod can actually run on.
  Your PVC sitting in `Pending` can be perfectly normal.
- **`reclaimPolicy`** — `Delete` (the default) destroys the volume *and its data* when the PVC is
  deleted; `Retain` keeps the PV and data for manual recovery.

This cluster's default StorageClass is **`local-path`** (provisioner `rancher.io/local-path`,
`WaitForFirstConsumer`, `Delete`): it creates a directory on the node where the Pod runs.

Everything in this lab happens in the empty `pvc-lab` namespace. You will also create one
cluster-scoped StorageClass, `local-retain`; cleanup removes it.
