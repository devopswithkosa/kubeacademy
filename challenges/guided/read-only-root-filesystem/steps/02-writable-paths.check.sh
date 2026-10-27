#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=readonly-lab
C='{.spec.template.spec.containers[0]'
check_eq "readOnlyRootFilesystem is still true" true jp deploy/web "$NS" "$C.securityContext.readOnlyRootFilesystem}"
check_eq "A volume is mounted at /tmp" /tmp jp deploy/web "$NS" "$C.volumeMounts[?(@.mountPath==\"/tmp\")].mountPath}"
check    "Rollout finished" wait_deploy "$NS" web 90s
check    "nginx answers on port 8080" kubectl -n "$NS" exec deploy/web -- wget -qO- http://localhost:8080
check_sh "The image filesystem is read-only" '! kubectl -n "$NS" exec deploy/web -- touch /etc/nginx/lab-check'
check_eq "/tmp is writable" ok kubectl -n "$NS" exec deploy/web -- sh -c 'touch /tmp/lab-check && echo ok'

checks_done
