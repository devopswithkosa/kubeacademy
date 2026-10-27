# Solution

```bash
kubectl get nodes                        # {{WORKER}}  NotReady
kubectl describe node {{WORKER}} | grep -A6 Conditions
# Kubelet stopped posting node status.
ssh {{WORKER}}
systemctl status kubelet                 # inactive (dead), disabled
```

Start it and make it start on boot — then watch it fail:

```bash
systemctl enable --now kubelet
systemctl status kubelet                 # activating (auto-restart) ... exit-code
journalctl -u kubelet -n 20 --no-pager
# failed to load kubelet config file, path: {{BAD_CONFIG}} ... no such file or directory
ls /var/lib/kubelet/                     # config.yaml is the file kubeadm wrote
```

Find where the path comes from and fix it:

```bash
systemctl cat kubelet | grep -B2 -- --config
# /usr/lib/systemd/system/kubelet.service.d/10-kubeadm.conf   (or /etc/systemd/system/...)
# Environment="KUBELET_CONFIG_ARGS=--config={{BAD_CONFIG}}"
sed -i 's#{{BAD_CONFIG}}#/var/lib/kubelet/config.yaml#' <that drop-in file>
systemctl daemon-reload
systemctl restart kubelet
systemctl is-active kubelet; systemctl is-enabled kubelet
exit
kubectl get nodes -w                     # {{WORKER}} Ready after ~10-40s
```

**Why:** the kubelet is the node agent; when it stops, the node stops sending heartbeats and
the node controller marks it NotReady (and, after 5 minutes, evicts its Pods). On kubeadm
nodes the kubelet's flags come from the systemd drop-in `10-kubeadm.conf`, which points it at
`/var/lib/kubelet/config.yaml` with `--config`. Any edit to a unit or drop-in needs
`systemctl daemon-reload`, and `enable` is what makes it survive a reboot.

Docs: https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/kubelet-integration/
