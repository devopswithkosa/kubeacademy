#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

KEYS="net.bridge.bridge-nf-call-iptables net.ipv6.conf.all.forwarding net.ipv4.ip_forward net.netfilter.nf_conntrack_max"

# Remove cri-dockerd unless it was already installed before this lab.
if [[ ! -f "$KA_STATE/preinstalled" ]]; then
  as_root systemctl disable --now cri-docker.service cri-docker.socket >/dev/null 2>&1 || true
  as_root dpkg --purge cri-dockerd >/dev/null 2>&1 || true
  as_root systemctl daemon-reload >/dev/null 2>&1 || true
  as_root systemctl reset-failed cri-docker.service >/dev/null 2>&1 || true
fi
rm -f "$HOME/cri-dockerd.deb"

# Remove sysctl files created during the lab that set one of our keys.
if [[ -f "$KA_STATE/sysctl.d.list" ]]; then
  for f in /etc/sysctl.d/*; do
    [[ -f "$f" ]] || continue
    if grep -qxF "$(basename "$f")" "$KA_STATE/sysctl.d.list"; then
      # Existed before the lab: put back the original content if it was edited.
      orig="$KA_STATE/sysctl.d.orig/$(basename "$f")"
      if [[ -f "$orig" && ! -L "$f" ]] && ! cmp -s "$orig" "$f"; then as_root cp "$orig" "$f"; fi
      continue
    fi
    for key in $KEYS; do
      if grep -qF "$key" "$f"; then as_root rm -f "$f"; echo "removed $f"; break; fi
    done
  done
fi
if [[ -f "$KA_STATE/sysctl.conf.orig" ]]; then
  as_root cp "$KA_STATE/sysctl.conf.orig" /etc/sysctl.conf || true
fi

# Put the live values back the way they were.
if [[ -f "$KA_STATE/sysctl.orig" ]]; then
  while IFS='=' read -r key value; do
    [[ -n "$key" && -n "$value" ]] || continue
    as_root sysctl -qw "$key=$value" >/dev/null 2>&1 || true
  done < "$KA_STATE/sysctl.orig"
fi
true
