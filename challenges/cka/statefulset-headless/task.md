# Task

In namespace `{{NS}}`:

1. Create a **headless** Service **`{{SVC}}`** that selects Pods with label `app={{STS}}` on TCP port 80
2. Create a StatefulSet **`{{STS}}`** that:
   - uses the Service `{{SVC}}` as its governing service
   - runs **{{REPLICAS}}** replicas of `nginx:1.27-alpine` with the Pod label `app={{STS}}`
   - gives **each** Pod its own PersistentVolumeClaim from a `volumeClaimTemplates` entry named
     **`{{CLAIM}}`**: access mode ReadWriteOnce, **{{SIZE}}**, default StorageClass
   - mounts that volume at **`{{MOUNT_PATH}}`**
3. All Pods `{{STS}}-0` … must be Ready, and each must be resolvable inside the cluster as
   `<pod>.{{SVC}}.{{NS}}.svc.cluster.local`

Docs: Concepts → Workloads → Workload Management → StatefulSets
