#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS     gpu-jobs render ml-batch
choose DEPLOY render-farm trainer inference
# The node label the Deployment's nodeSelector asks for.
choose VARIANT 1 2 3
case "$VARIANT" in
  1) derive LABEL_KEY accelerator; derive LABEL_VALUE nvidia-t4 ;;
  2) derive LABEL_KEY gpu-type;    derive LABEL_VALUE nvidia-a100 ;;
  3) derive LABEL_KEY hardware;    derive LABEL_VALUE gpu-l4 ;;
esac
