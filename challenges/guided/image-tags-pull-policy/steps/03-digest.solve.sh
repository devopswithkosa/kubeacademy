#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

DIGEST=$(kubectl -n images-lab get pods -l app=web \
  -o jsonpath='{.items[0].status.containerStatuses[0].imageID}' | sed 's/.*@//')
kubectl -n images-lab set image deployment/web "web=nginx:1.27-alpine@$DIGEST"
wait_deploy images-lab web 120s
