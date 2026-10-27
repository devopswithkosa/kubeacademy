#!/usr/bin/env bash
# Reference answer for this step, run by `lab selftest --solve`.
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n sts-lab exec web-0 -- sh -c 'echo web-0 > /usr/share/nginx/html/index.html'
kubectl -n sts-lab exec web-1 -- sh -c 'echo web-1 > /usr/share/nginx/html/index.html'

# Wait until the per-Pod DNS record answers (headless records can lag a few seconds).
for _ in $(seq 1 30); do
  [[ "$(kubectl -n sts-lab exec web-1 -- wget -qO- -T 5 http://web-0.web 2>/dev/null)" == web-0 ]] && exit 0
  sleep 2
done
echo "web-0.web did not answer from web-1" >&2
exit 1
