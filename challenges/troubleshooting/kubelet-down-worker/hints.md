A node goes NotReady when its kubelet stops reporting. `ssh {{WORKER}}` and run `systemctl status kubelet`.
---
Starting it isn't enough: `journalctl -u kubelet -n 30 --no-pager` says what it can't find. Is it enabled?
---
`systemctl cat kubelet` shows the drop-in that sets `--config=`. Compare that path with the files in `/var/lib/kubelet/`, then `systemctl daemon-reload`, `systemctl enable --now kubelet`.
