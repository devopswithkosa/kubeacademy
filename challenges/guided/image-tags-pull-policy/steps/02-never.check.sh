#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=images-lab
check    "Pod never exists"                      kubectl -n "$NS" get pod never
check_eq "imagePullPolicy is Never"  Never       jp pod/never "$NS" '{.spec.containers[0].imagePullPolicy}'
check_eq "Pod is stuck in ErrImageNeverPull" ErrImageNeverPull \
  jp pod/never "$NS" '{.status.containerStatuses[0].state.waiting.reason}'

checks_done
