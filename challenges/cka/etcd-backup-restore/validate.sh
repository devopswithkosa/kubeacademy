#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"
source "$CHALLENGE_DIR/etcd-common.sh"

ORIG=$(vol_path "$KA_STATE/etcd.yaml" etcd-data)
ORIG=${ORIG:-/var/lib/etcd}

snapshot_ok() {
  as_root test -s "$SNAP" || return 1
  if command -v etcdutl >/dev/null 2>&1; then
    as_root etcdutl snapshot status "$SNAP"
  else
    as_root env ETCDCTL_API=3 etcdctl snapshot status "$SNAP"
  fi
}

# The manifest change is the evidence of work: health checks only count once it's made.
manifest_uses_new() {
  as_root grep -Eq "^[[:space:]]*path:[[:space:]]*[\"']?${DATADIR%/}/?[\"']?[[:space:]]*$" "$MANIFEST"
}

etcd_pod_on_new_dir() {
  manifest_uses_new || return 1
  local i
  for i in $(seq 1 24); do
    if [[ "$(pod_hostdir)" == "${DATADIR%/}" ]] && etcd_pod_ready; then return 0; fi
    sleep 5
  done
  return 1
}

check    "Snapshot $SNAP exists and is a valid etcd snapshot"   snapshot_ok
check    "$DATADIR holds restored etcd data"                     as_root test -f "$DATADIR/member/snap/db"
check    "etcd static Pod manifest uses $DATADIR"                manifest_uses_new
check_sh "API server is healthy"                                 'manifest_uses_new && wait_api 120'
check    "etcd Pod is Running and Ready on $DATADIR"             etcd_pod_on_new_dir
check_sh "Namespace $MARKER is back (restored from the snapshot)" '
  manifest_uses_new &&
  [[ "$(kubectl get namespace "$MARKER" -o jsonpath={.status.phase})" == Active ]]
'

guard    "Original data directory $ORIG was not removed"         as_root test -d "$ORIG/member"

checks_done
