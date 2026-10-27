#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

SC=storageclass/$SC_NAME
JP='{range .items[*]}{.metadata.name}|{.metadata.annotations.storageclass\.kubernetes\.io/is-default-class}|{.metadata.annotations.storageclass\.beta\.kubernetes\.io/is-default-class}{"\n"}{end}'
DEFAULTS=$(jp storageclass "" "$JP" | awk -F'|' '$2 == "true" || $3 == "true" {print $1}')

check    "StorageClass '$SC_NAME' exists"            kubectl get "$SC"
check_eq "Provisioner is rancher.io/local-path"   rancher.io/local-path  jp "$SC" "" '{.provisioner}'
check_eq "volumeBindingMode is WaitForFirstConsumer"  WaitForFirstConsumer  jp "$SC" "" '{.volumeBindingMode}'
check_eq "$SC_NAME is marked as default"  true \
  jp "$SC" "" '{.metadata.annotations.storageclass\.kubernetes\.io/is-default-class}'
check_eq "$SC_NAME is the only default StorageClass"  "$SC_NAME"  echo "$DEFAULTS"
guard_sh "The previously default StorageClass(es) still exist" '
  while read -r sc; do
    [[ -z "$sc" ]] || kubectl get storageclass "$sc" || exit 1
  done < "$KA_STATE/defaults"
'

checks_done
