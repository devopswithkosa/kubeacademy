#!/usr/bin/env bash
# One check per requirement; partial credit = passed checks / total checks.
#
# RULE: every check_* must FAIL on the untouched starting state (verify with `lab selftest <id>`).
# Constraints that are already true at the start ("image unchanged", "still 1 replica") are
# guards: they never earn points by themselves, but breaking them still costs points.
source "${KA_LIB:?run via ./lab}/checks.sh"

# Real requirements — false until the candidate does the work.
check_eq "Deployment 'demo' has $REPLICAS replicas"  "$REPLICAS"  jp deploy/demo "$NS" '{.spec.replicas}'
# check_sh snippets run in this shell, so $NS, $REPLICAS and helper functions are available.
check_sh "$REPLICAS Pods are Running" '
  [[ "$(kubectl -n "$NS" get pods -l app=demo --no-headers | grep -c Running)" == "$REPLICAS" ]]
'

# Constraints — true at the start, must stay true.
guard_eq "Image is unchanged"  nginx:1.27-alpine  jp deploy/demo "$NS" '{.spec.template.spec.containers[0].image}'

checks_done
