#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

kubectl -n shutdown-lab patch deploy worker --type=json -p='[{"op":"replace","path":"/spec/template/spec/containers/0/command","value":["sh","-c","trap '"'"'echo SIGTERM received, finishing job...; sleep 3; echo bye; exit 0'"'"' TERM; echo working; while true; do sleep 1; done"]}]'
wait_deploy shutdown-lab worker 120s
