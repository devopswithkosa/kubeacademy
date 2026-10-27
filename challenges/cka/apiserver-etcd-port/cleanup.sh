#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"

bash "$CHALLENGE_DIR/restore.sh"
rm -f "$KA_STATE/kube-apiserver.yaml"
