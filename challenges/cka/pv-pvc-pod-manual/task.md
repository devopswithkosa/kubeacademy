# Task

Provide static storage to an application in namespace `{{NS}}`.

1. Create a PersistentVolume **`{{PV}}`**:
   - capacity **{{SIZE}}**, access mode **{{ACCESS_MODE}}**
   - `hostPath` **`{{HOST_DIR}}`**
   - `storageClassName` **`{{SC_NAME}}`** (a class name only — no StorageClass object is needed)
   - reclaim policy **Retain**
2. Create a PersistentVolumeClaim **`{{PVC}}`** in `{{NS}}` requesting **{{SIZE}}** with access mode
   {{ACCESS_MODE}} that binds to `{{PV}}`
3. Create a Pod **`{{POD}}`** in `{{NS}}` with image `nginx:1.27-alpine` that mounts the claim at
   **`{{MOUNT}}`**
4. Using the Pod, write a file **`{{MOUNT}}/{{FILE_NAME}}`** containing exactly **`{{FILE_TEXT}}`**

Note: the cluster has a default StorageClass.

Docs: Tasks → Configure Pods and Containers → Configure a Pod to Use a PersistentVolume for Storage
