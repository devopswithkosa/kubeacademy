#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=debug-lab
check    "Pod app-debug exists"                     kubectl -n "$NS" get pod app-debug
check_match "app-debug has a busybox:1.36 container" 'busybox:1\.36' \
  jp pod/app-debug "$NS" '{.spec.containers[*].image}'
check_match "app-debug still has the pause app container" 'pause:3\.10' \
  jp pod/app-debug "$NS" '{.spec.containers[*].image}'
check_eq "app-debug shares the process namespace" true \
  jp pod/app-debug "$NS" '{.spec.shareProcessNamespace}'
check_sh "The original Pod app has no extra regular containers" '
  [[ "$(jp pod/app "$NS" "{.spec.containers[*].name}")" == app ]]
'

checks_done
