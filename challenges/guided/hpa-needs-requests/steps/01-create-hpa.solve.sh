#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n hpa-lab autoscale deployment web --cpu-percent=50 --min=1 --max=5
