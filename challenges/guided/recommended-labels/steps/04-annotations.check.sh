#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=labels-lab
check_eq "Annotation example.com/owner=team-shop" team-shop \
  jp deploy/frontend "$NS" '{.metadata.annotations.example\.com/owner}'
check_eq "Annotation example.com/runbook is the runbook URL" https://wiki.example.com/shop/frontend \
  jp deploy/frontend "$NS" '{.metadata.annotations.example\.com/runbook}'
check_eq "No runbook label was added" "" jp deploy/frontend "$NS" '{.metadata.labels.runbook}'

checks_done
