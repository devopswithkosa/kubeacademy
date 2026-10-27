#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=emptydir-lab
check_sh "Pod shared has an emptyDir volume html" '
  kubectl -n "$NS" get pod shared -o jsonpath="{.spec.volumes[?(@.name==\"html\")].emptyDir}" | grep -q "{"
'
check_sh "Containers writer and web exist" '
  names=" $(jp pod/shared "$NS" "{.spec.containers[*].name}") "
  [[ "$names" == *" writer "* && "$names" == *" web "* ]]
'
check_sh "Pod shared is Ready (2/2)" 'kubectl -n "$NS" wait --for=condition=Ready pod/shared --timeout=90s'
check_sh "nginx serves the file the writer produces" '
  kubectl -n "$NS" exec shared -c web -- wget -qO- -T 3 http://localhost | grep -qE "[0-9]{2}:[0-9]{2}:[0-9]{2}"
'

checks_done
