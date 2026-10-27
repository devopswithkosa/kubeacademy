#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

CRDS="$HOME/$CRDS_FILE"
SUBJ="$HOME/$DOC_FILE"
# has <name>: the resource name appears as a whole word (plain list, yaml or json output).
has() { grep -Eq "(^|[^a-z])$1(\.cert-manager\.io)?([^a-z]|\$)" "$CRDS"; }

check    "~/$CRDS_FILE exists and is not empty"    test -s "$CRDS"
check_sh "Lists certificates.cert-manager.io"                  'has certificates'
check_sh "Lists certificaterequests.cert-manager.io"           'has certificaterequests'
check_sh "Lists issuers.cert-manager.io"                       'has issuers'
check_sh "Lists clusterissuers.cert-manager.io"                'has clusterissuers'
check    "~/$DOC_FILE exists and is not empty"   test -s "$SUBJ"
check_sh "Documents the Certificate resource's $FIELD field" '
  grep -Eq "KIND:[[:space:]]*Certificate[[:space:]]*$" "$SUBJ" && grep -Eiq "$FIELD" "$SUBJ"
'
check_sh "Shows the $FIELD's fields ($FIELD_A, $FIELD_B, ...)" '
  grep -Eq "^[[:space:]]*$FIELD_A([[:space:]]|$)" "$SUBJ" && grep -Eq "^[[:space:]]*$FIELD_B([[:space:]]|$)" "$SUBJ"
'

checks_done
