`dpkg -i <file>` installs a local .deb. `systemctl` can enable and start a unit in one go.
---
Values set with `sysctl -w` are lost on reboot. Files in `/etc/sysctl.d/` ending in `.conf` are read at boot.
---
Write the four `key=value` lines to e.g. `/etc/sysctl.d/99-cri.conf`, then load every config file with `sysctl --system` and check each value with `sysctl <key>`.
