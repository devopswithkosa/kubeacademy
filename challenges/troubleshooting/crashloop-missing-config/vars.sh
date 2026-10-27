#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS      orders fulfilment shipping
derive DEPLOY  "${NS%s}-worker"
derive CM      "$DEPLOY-config"
fixed  MOUNT   /etc/worker
# The file the command reads vs. the key the ConfigMap actually has (same mistake, different names).
choose VARIANT 1 2 3
case "$VARIANT" in
  1) derive CONF_FILE app.conf;      derive CM_KEY app.config ;;
  2) derive CONF_FILE worker.yaml;   derive CM_KEY worker.yml ;;
  3) derive CONF_FILE settings.ini;  derive CM_KEY setting.ini ;;
esac
