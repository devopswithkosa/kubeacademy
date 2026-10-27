#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=emptydir-lab
V='{.spec.volumes[?(@.name=="cache")].emptyDir'
check_eq "emptyDir cache has medium Memory" Memory jp pod/ramdisk "$NS" "$V.medium}"
check_sh "sizeLimit is 64Mi" '
  [[ "$(to_mebibytes "$(jp pod/ramdisk "$NS" "{.spec.volumes[?(@.name==\"cache\")].emptyDir.sizeLimit}")")" == 64 ]]
'
check_sh "Pod ramdisk is Ready" 'kubectl -n "$NS" wait --for=condition=Ready pod/ramdisk --timeout=90s'
check_sh "/cache is a tmpfs mount" '
  kubectl -n "$NS" exec ramdisk -- df /cache | grep -q tmpfs
'

checks_done
