#!/usr/bin/env bash
# Which Certificate field to document, and the file names to save to.
source "${KA_LIB:?run via ./lab}/vars.sh"

choose FIELD     subject privateKey issuerRef
# Two sub-fields that `kubectl explain certificate.spec.<FIELD>` lists under FIELDS.
case "$FIELD" in
  subject)    f1=organizations;  f2=countries ;;
  privateKey) f1=algorithm;      f2=rotationPolicy ;;
  issuerRef)  f1=group;          f2=kind ;;
esac
derive FIELD_A   "$f1"
derive FIELD_B   "$f2"
choose CRDS_FILE cert-manager-crds.yaml cert-manager-crd-list.yaml cm-crds.yaml
derive DOC_FILE  "certificate-$FIELD.txt"
