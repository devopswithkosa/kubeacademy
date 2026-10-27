#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=debug-lab
check_match "Pod app has a busybox:1.36 ephemeral container" 'busybox:1\.36' \
  jp pod/app "$NS" '{.spec.ephemeralContainers[*].image}'
check_match "It targets container app" '(^| )app( |$)' \
  jp pod/app "$NS" '{.spec.ephemeralContainers[*].targetContainerName}'
check_eq "The app container was not restarted" 0 \
  jp pod/app "$NS" '{.status.containerStatuses[0].restartCount}'

checks_done
