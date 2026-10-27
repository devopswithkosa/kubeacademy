#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=sts-lab
check_eq "web-0 serves 'web-0' from its volume" web-0 \
  kubectl -n "$NS" exec web-0 -- cat /usr/share/nginx/html/index.html
check_eq "web-1 serves 'web-1' from its volume" web-1 \
  kubectl -n "$NS" exec web-1 -- cat /usr/share/nginx/html/index.html
check_eq "web-1 reaches web-0 by its DNS name web-0.web" web-0 \
  kubectl -n "$NS" exec web-1 -- wget -qO- -T 5 http://web-0.web

checks_done
