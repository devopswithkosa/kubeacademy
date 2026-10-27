#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS        checkout-svc auth-svc catalog-svc
choose APP       checkout-api auth-api catalog-api
derive PDB       "$APP-pdb"
number REPLICAS  3 4
choose PDB_FIELD minAvailable maxUnavailable
# Both variants leave exactly one voluntary disruption allowed.
if [[ "$PDB_FIELD" == minAvailable ]]; then
  derive PDB_VALUE "$(( REPLICAS - 1 ))"
else
  derive PDB_VALUE 1
fi
