# Task

During a clean-up someone deleted the `{{DB}}` Deployment **and** its PersistentVolumeClaim
in the `{{NS}}` namespace. The data survived: the PersistentVolume `{{PV}}` uses the
`Retain` reclaim policy and has been made available again. It is the only PV meant for this
database.

1. Create a PersistentVolumeClaim named `{{DB}}` in the `{{NS}}` namespace:
   - access mode **ReadWriteOnce**
   - storage request **{{SIZE}}**
   - it must bind to the existing PV `{{PV}}` (do not provision a new volume)
2. Edit the Deployment manifest at `~/mariadb-deploy.yaml` so that it mounts the PVC `{{DB}}`.
3. Apply the manifest.
4. The `{{DB}}` Deployment must be Running and stable.

Docs: Concepts → Storage → Persistent Volumes
