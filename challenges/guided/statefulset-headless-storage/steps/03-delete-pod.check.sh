#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=sts-lab
check_sh "web-0 was recreated (newer than web-1)" '
  t0=$(jp pod/web-0 "$NS" "{.metadata.creationTimestamp}")
  t1=$(jp pod/web-1 "$NS" "{.metadata.creationTimestamp}")
  [[ -n "$t0" && -n "$t1" && "$t0" > "$t1" ]]
'
check_sh "web-0 is Ready" 'kubectl -n "$NS" wait --for=condition=Ready pod/web-0 --timeout=90s'
check_eq "web-0 still uses PVC www-web-0" www-web-0 \
  jp pod/web-0 "$NS" '{.spec.volumes[?(@.name=="www")].persistentVolumeClaim.claimName}'
check_eq "Its data survived" web-0 kubectl -n "$NS" exec web-0 -- cat /usr/share/nginx/html/index.html

checks_done
