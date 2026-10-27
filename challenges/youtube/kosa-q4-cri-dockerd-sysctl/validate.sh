#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

SVC=cri-docker.service

# Persisted = a matching "key = value" line in /etc/sysctl.conf or /etc/sysctl.d/*.conf.
persisted() {
  local key="${1//./\\.}" value="$2"
  cat /etc/sysctl.conf /etc/sysctl.d/*.conf 2>/dev/null |
    grep -Eq "^[[:space:]]*${key}[[:space:]]*=[[:space:]]*${value}[[:space:]]*$"
}

# cri-dockerd needs a Docker Engine to keep running. With Docker present it must be active;
# without it we accept a unit that was started at least once (it then fails and restarts).
cri_started() {
  [[ "$(systemctl is-active "$SVC" 2>/dev/null)" == active ]] && return 0
  if systemctl is-active --quiet docker.service 2>/dev/null || [[ -S /var/run/docker.sock ]]; then
    return 1
  fi
  local started
  started=$(systemctl show "$SVC" -p ExecMainStartTimestampMonotonic --value 2>/dev/null)
  [[ "${started:-0}" =~ ^[0-9]+$ ]] && (( started > 0 ))
}

check_sh "Package cri-dockerd is installed"   'dpkg -s cri-dockerd 2>/dev/null | grep -q "^Status: install ok installed"'
check_eq "cri-docker service is enabled"      enabled  systemctl is-enabled "$SVC"
check    "cri-docker service was started"     cri_started
# bridge-nf-call-iptables and ip_forward are already 1 on this cluster, so their live values
# are guards; the persisted file (below) is what shows the work.
guard_eq "net.bridge.bridge-nf-call-iptables = 1"   1      sysctl -n net.bridge.bridge-nf-call-iptables
guard_eq "net.ipv4.ip_forward = 1"                  1      sysctl -n net.ipv4.ip_forward
check_sh "net.ipv6.conf.all.forwarding = 1 (live and persisted)" '
  [[ "$(sysctl -n net.ipv6.conf.all.forwarding)" == 1 ]] && persisted net.ipv6.conf.all.forwarding 1
'
check_eq "net.netfilter.nf_conntrack_max = 131072"  131072 sysctl -n net.netfilter.nf_conntrack_max
check_sh "All four settings persist in /etc/sysctl.conf or /etc/sysctl.d/*.conf" '
  persisted net.bridge.bridge-nf-call-iptables 1 &&
  persisted net.ipv6.conf.all.forwarding 1 &&
  persisted net.ipv4.ip_forward 1 &&
  persisted net.netfilter.nf_conntrack_max 131072
'

checks_done
