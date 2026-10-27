#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=sidecar-lab
P='{.spec.template.spec.initContainers[?(@.name=="log-shipper")]'
check_eq    "log-shipper is an init container with restartPolicy Always" Always \
  jp deploy/web "$NS" "$P.restartPolicy}"
check_match "log-shipper mounts /var/log/nginx" '/var/log/nginx' \
  jp deploy/web "$NS" "$P.volumeMounts[*].mountPath}"
check       "Rollout finished" wait_deploy "$NS" web 90s
check_sh    "The sidecar is running and ready" '
  kubectl -n "$NS" get pods -l app=web \
    -o jsonpath="{.items[*].status.initContainerStatuses[?(@.name==\"log-shipper\")].ready}" | grep -q true
'

checks_done
