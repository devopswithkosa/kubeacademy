#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n labels-lab annotate deployment frontend --overwrite \
  example.com/owner=team-shop example.com/runbook=https://wiki.example.com/shop/frontend
