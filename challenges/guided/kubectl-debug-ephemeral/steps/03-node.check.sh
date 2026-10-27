#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

W=$(ka_worker)
# "<namespace> <name> <node>" of every node debugger Pod for the worker.
debuggers() {
  kubectl get pods -A -o jsonpath='{range .items[*]}{.metadata.namespace}{" "}{.metadata.name}{" "}{.spec.nodeName}{"\n"}{end}' |
    grep -E " node-debugger-$W-"
}

check_sh "A node-debugger Pod for $W was created" 'debuggers'
check_sh "It ran on $W" 'debuggers | grep -qE " $W\$"'
check_sh "It used busybox:1.36 with the host filesystem" '
  read -r ns name _ < <(debuggers | head -1)
  [[ "$(jp "pod/$name" "$ns" "{.spec.containers[0].image}")" == busybox:1.36 ]] &&
  [[ "$(jp "pod/$name" "$ns" "{.spec.volumes[*].hostPath.path}")" == */* ]]
'

checks_done
