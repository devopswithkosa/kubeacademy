#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=images-lab
check    "Pod pinned exists"                      kubectl -n "$NS" get pod pinned
check_eq "Image is busybox:1.36"   busybox:1.36   jp pod/pinned "$NS" '{.spec.containers[0].image}'
check_eq "imagePullPolicy is IfNotPresent" IfNotPresent jp pod/pinned "$NS" '{.spec.containers[0].imagePullPolicy}'
check_eq "Pod is Running"          Running        jp pod/pinned "$NS" '{.status.phase}'

checks_done
