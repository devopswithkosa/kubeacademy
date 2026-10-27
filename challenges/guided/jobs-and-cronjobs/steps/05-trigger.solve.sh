#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n jobs-lab create job report-manual --from=cronjob/report
kubectl -n jobs-lab wait --for=condition=complete job/report-manual --timeout=120s
