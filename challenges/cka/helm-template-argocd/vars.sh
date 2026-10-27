#!/usr/bin/env bash
# The chart version and the repo name stay fixed (the exam names them); the target
# namespace and output file vary.
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS         argocd gitops argo-cd-system
choose OUT_FILE   argocd-rendered.yaml argocd-manifests.yaml argo-cd.yaml
