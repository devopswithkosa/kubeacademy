#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS      app-team1 ci-builds release-zone
choose SA      cicd-token deployer build-bot
choose ROLE    deployment-clusterrole workload-creator app-creator
derive BINDING "$ROLE-binding"
