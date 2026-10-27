#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=pvc-lab
check_eq "StorageClass local-retain uses rancher.io/local-path" rancher.io/local-path \
  jp storageclass/local-retain "" '{.provisioner}'
check_eq "local-retain has reclaimPolicy Retain" Retain jp storageclass/local-retain "" '{.reclaimPolicy}'
check_sh "local-retain is not the default class" '
  [[ "$(jp storageclass/local-retain "" "{.metadata.annotations.storageclass\.kubernetes\.io/is-default-class}")" != true ]]
'
check_eq "PVC keep uses local-retain" local-retain jp pvc/keep "$NS" '{.spec.storageClassName}'
check_sh "Pod keeper is Ready" 'kubectl -n "$NS" wait --for=condition=Ready pod/keeper --timeout=90s'
check_eq "PVC keep is Bound" Bound jp pvc/keep "$NS" '{.status.phase}'
check_sh "Its PV has reclaimPolicy Retain" '
  pv=$(jp pvc/keep "$NS" "{.spec.volumeName}")
  [[ -n "$pv" && "$(jp pv/"$pv" "" "{.spec.persistentVolumeReclaimPolicy}")" == Retain ]]
'

checks_done
