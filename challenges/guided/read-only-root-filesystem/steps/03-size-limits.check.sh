#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=readonly-lab
check_sh "Every emptyDir volume has sizeLimit 64Mi" '
  lines=$(kubectl -n "$NS" get deploy web \
    -o jsonpath="{range .spec.template.spec.volumes[*]}{.name}{\"|\"}{.emptyDir}{\"|\"}{.emptyDir.sizeLimit}{\"\\n\"}{end}" \
    | awk -F"|" "\$2 != \"\"")
  [[ -n "$lines" ]] || exit 1
  while IFS="|" read -r name ed size; do
    [[ $(to_mebibytes "$size") == 64 ]] || exit 1
  done <<< "$lines"
'
check_eq "readOnlyRootFilesystem is still true" true \
  jp deploy/web "$NS" '{.spec.template.spec.containers[0].securityContext.readOnlyRootFilesystem}'
check    "Rollout finished" wait_deploy "$NS" web 90s
check    "nginx answers on port 8080" kubectl -n "$NS" exec deploy/web -- wget -qO- http://localhost:8080

checks_done
