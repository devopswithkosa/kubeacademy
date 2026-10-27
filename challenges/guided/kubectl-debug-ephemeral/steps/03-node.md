# A shell on the node — through the API

`kubectl debug node/<name>` starts a Pod **on that node** with the host's PID and network
namespaces and the node's root filesystem mounted at **`/host`**. No SSH keys needed, and it
goes through RBAC and audit logging.

```bash
kubectl -n debug-lab debug node/{{WORKER}} -it --image=busybox:1.36
```

Inside:

```sh
ps | head                       # host processes (kubelet, containerd, ...)
chroot /host                    # switch to the node's own filesystem and tools
systemctl status kubelet --no-pager | head -5
crictl ps | head                # containers on this node
exit; exit
```

The debugger Pod is called `node-debugger-{{WORKER}}-xxxxx` and stays in `Completed` state
after you exit; delete it when you're done. Because it is effectively root on the node, grant
`kubectl debug node` (Pod create with hostPID/hostNetwork/hostPath) only to admins.

When you've been on the node, run `lab check`.

<!-- solution -->
```bash
kubectl -n debug-lab debug node/{{WORKER}} -it --image=busybox:1.36
# inside: chroot /host; crictl ps; exit; exit
```
