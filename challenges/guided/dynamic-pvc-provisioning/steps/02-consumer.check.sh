#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

NS=pvc-lab
check_eq "Pod writer mounts PVC data" data \
  jp pod/writer "$NS" '{.spec.volumes[*].persistentVolumeClaim.claimName}'
check_sh "Pod writer is Ready" 'kubectl -n "$NS" wait --for=condition=Ready pod/writer --timeout=90s'
check_eq "PVC data is Bound" Bound jp pvc/data "$NS" '{.status.phase}'
check_sh "A PV was provisioned for it" '
  pv=$(jp pvc/data "$NS" "{.spec.volumeName}"); [[ -n "$pv" ]] && kubectl get pv "$pv"
'
check_eq "/data/hello.txt contains hello" hello kubectl -n "$NS" exec writer -- cat /data/hello.txt

checks_done
