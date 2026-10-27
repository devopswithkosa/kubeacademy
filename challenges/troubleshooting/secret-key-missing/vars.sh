#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS      crm-app shop-backend hr-portal
choose APP     contacts-api cart-api leave-tracker
derive SECRET  "$APP-credentials"
choose VARIANT 1 2 3
case "$VARIANT" in
  1) derive SKEY db-password;   derive ENV_VAR DB_PASSWORD ;;
  2) derive SKEY api-token;     derive ENV_VAR API_TOKEN ;;
  3) derive SKEY smtp-password; derive ENV_VAR SMTP_PASSWORD ;;
esac
choose SVALUE  Kx7-pr0d-2026 s3cure-Tr41n-9 v4ult-Rot8-41
