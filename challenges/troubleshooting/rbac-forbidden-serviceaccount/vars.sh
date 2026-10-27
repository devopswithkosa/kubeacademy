#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS     ci build release
choose SA     deployer ci-bot pipeline
fixed  RUNNER pipeline-runner
# What the runner has to list before every job, and the Role the task asks for.
choose VARIANT 1 2 3
case "$VARIANT" in
  1) derive RESOURCE pods;       derive LIST_KIND PodList;       derive ROLE pod-reader ;;
  2) derive RESOURCE configmaps; derive LIST_KIND ConfigMapList; derive ROLE configmap-reader ;;
  3) derive RESOURCE services;   derive LIST_KIND ServiceList;   derive ROLE service-reader ;;
esac
derive BINDING "$SA-$ROLE"
