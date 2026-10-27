#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=qos-lab
check    "Pod hog exists"                kubectl -n "$NS" get pod hog
check_sh "hog has a memory limit"        '[[ -n "$(jp pod/hog "$NS" "{.spec.containers[0].resources.limits.memory}")" ]]'
check_match "hog was OOMKilled" 'OOMKilled' \
  jp pod/hog "$NS" '{.status.containerStatuses[0].lastState.terminated.reason} {.status.containerStatuses[0].state.terminated.reason}'

checks_done
