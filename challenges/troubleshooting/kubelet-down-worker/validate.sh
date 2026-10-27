#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

W=$(cat "$KA_STATE/worker" 2>/dev/null || ka_worker)

node_ready() {
  local i
  for i in $(seq 1 12); do
    [[ "$(jp "node/$W" "" '{.status.conditions[?(@.type=="Ready")].status}')" == True ]] && return 0
    sleep 5
  done
  return 1
}

check    "Node $W is Ready"                        node_ready
check    "kubelet is active on $W"                 on_node "$W" 'systemctl is-active --quiet kubelet'
check    "kubelet is enabled on $W"                on_node "$W" 'systemctl is-enabled --quiet kubelet'
# Read --config from the running kubelet's own command line (not the unit file), so this
# can't pass while the kubelet is still stopped.
check    "Running kubelet uses an existing --config file on $W" on_node "$W" '
  pid=$(systemctl show kubelet -p MainPID --value)
  [ -n "$pid" ] && [ "$pid" != 0 ] || exit 1
  cfg=$(tr "\0" "\n" < "/proc/$pid/cmdline" | sed -n "s/^--config=//p" | tail -1)
  [ -n "$cfg" ] && [ -s "$cfg" ]
'
check_sh "kubelet stays up (no restarts during 15s)" '
  r1=$(on_node "$W" "systemctl show kubelet -p NRestarts --value")
  sleep 15
  r2=$(on_node "$W" "systemctl show kubelet -p NRestarts --value")
  [[ -n "$r1" && "$r1" == "$r2" ]] && on_node "$W" "systemctl is-active --quiet kubelet"
'

checks_done
