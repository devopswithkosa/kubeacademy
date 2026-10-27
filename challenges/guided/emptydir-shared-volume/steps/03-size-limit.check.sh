#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=emptydir-lab
check_sh "/cache/big was written (at least 32 MiB)" '
  mb=$(kubectl -n "$NS" exec ramdisk -- du -m /cache/big | cut -f1)
  (( ${mb:-0} >= 32 ))
'
check_sh "The file is capped by the 64Mi limit" '
  mb=$(kubectl -n "$NS" exec ramdisk -- du -m /cache/big | cut -f1)
  (( ${mb:-999} <= 65 ))
'
check_eq "Pod ramdisk is still Running" Running jp pod/ramdisk "$NS" '{.status.phase}'

checks_done
