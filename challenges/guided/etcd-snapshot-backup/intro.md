# Why this matters

**etcd is the cluster.** Every Deployment, Secret, ConfigMap and RBAC rule lives there; the
API server is just a front door. Lose etcd without a backup and you rebuild everything from
scratch. A regular, *verified* **etcd snapshot** is the single most important backup of a
kubeadm cluster — and taking one is a classic CKA task.

On this kubeadm cluster etcd runs as a **static Pod** on {{CONTROLPLANE}}
(`/etc/kubernetes/manifests/etcd.yaml`), listens on `https://127.0.0.1:2379` and requires
**mutual TLS** with the certificates in `/etc/kubernetes/pki/etcd/`.

A ConfigMap `marker` has been created in the `etcd-lab` namespace so the snapshot contains
something of yours. Run every command in this lab **on {{CONTROLPLANE}} as root**.

This lab is **non-destructive**: you take and verify a snapshot and write down the restore
procedure — you do **not** restore over the live cluster. Cleanup removes the files the lab
asks you to create in your home directory.
