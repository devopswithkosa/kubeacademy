#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS           webshop newsroom booking
choose APP          frontend portal storefront
choose OLD_TAG      1.25-alpine 1.26-alpine
fixed  NEW_TAG      1.27-alpine
derive CAUSE        "upgrade $APP to nginx $NEW_TAG"
derive HISTORY_FILE "/opt/rollouts/$APP-history.txt"
