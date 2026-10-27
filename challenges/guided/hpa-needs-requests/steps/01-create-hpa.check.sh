#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=hpa-lab
check    "HPA web exists"               kubectl -n "$NS" get hpa web
check_eq "Targets Deployment web"  web  jp hpa/web "$NS" '{.spec.scaleTargetRef.name}'
check_eq "minReplicas is 1"        1    jp hpa/web "$NS" '{.spec.minReplicas}'
check_eq "maxReplicas is 5"        5    jp hpa/web "$NS" '{.spec.maxReplicas}'
check_eq "CPU target is 50%"       50   jp hpa/web "$NS" '{.spec.metrics[0].resource.target.averageUtilization}'

checks_done
