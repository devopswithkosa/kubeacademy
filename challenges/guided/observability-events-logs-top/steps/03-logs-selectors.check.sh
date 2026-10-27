#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

F="$HOME/obs-web-logs.txt"
check    "~/obs-web-logs.txt exists and is not empty" test -s "$F"
check_sh "Lines are prefixed with the logger container" 'grep -q "^\[pod/web-[^ ]*/logger\]" "$F"'
check_sh "It contains logger output (tick lines)"     'grep -q " tick " "$F"'
check_sh "It covers both web Pods" '
  (( $(grep -o "^\[pod/web-[^/]*" "$F" | sort -u | wc -l) >= 2 ))
'
check_sh "Only the logger container is included"      '! grep -q "^\[pod/web-[^ ]*/nginx\]" "$F"'

checks_done
