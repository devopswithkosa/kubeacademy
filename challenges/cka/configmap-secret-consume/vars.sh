#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS           billing-app crm-system hr-portal
choose CM           app-settings service-config
choose SECRET       db-credentials api-credentials
choose POD          config-reader settings-check
choose LOG_LEVEL    debug info warn
choose APP_MODE     blue green canary
choose ENVNAME      APP_LOG_LEVEL SERVICE_LOG_LEVEL LOGLEVEL
choose SECRET_VALUE t0p-s3cret Pa55w0rd-42 kube-r0cks-99
choose SECRET_MOUNT /etc/credentials /etc/secret-volume
choose CONFIG_MOUNT /etc/app-config /config
