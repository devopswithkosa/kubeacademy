#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

NS=obs-lab
wait_deploy "$NS" web 120s
for _ in $(seq 1 15); do
  kubectl -n "$NS" logs -l app=web -c logger --since=1m --prefix > ~/obs-web-logs.txt
  (( $(grep -o "^\[pod/web-[^/]*" ~/obs-web-logs.txt | sort -u | wc -l) >= 2 )) && break
  sleep 3
done
