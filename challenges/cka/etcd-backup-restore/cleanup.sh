#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/k8s.sh"
source "$CHALLENGE_DIR/etcd-common.sh"

bash "$CHALLENGE_DIR/restore.sh"

BACKUP="$KA_STATE/etcd.yaml"
if [[ -f "$BACKUP" ]] && ! as_root cmp -s "$BACKUP" "$MANIFEST"; then
  cur=$(vol_path "$MANIFEST" etcd-data)
  orig=$(vol_path "$BACKUP" etcd-data)
  if [[ -n "$cur" && -n "$orig" && "$cur" != "$orig" ]] && as_root test -d "$cur/member" && api_up; then
    # The cluster now lives in the restored directory. Copy that (current) data back to the
    # original path and put the original manifest back, so nothing that happened since is lost.
    echo "moving etcd data from $cur back to $orig (the API server is down for ~1 min) ..."
    as_root mv "$MANIFEST" "$KA_STATE/etcd.candidate.yaml"
    for _ in $(seq 1 30); do etcd_running || break; sleep 3; done
    if as_root test -e "$orig"; then
      as_root rm -rf "${orig:?}.ka-old"
      as_root mv "$orig" "$orig.ka-old"
    fi
    as_root cp -a "$cur" "$orig"
    as_root cp "$BACKUP" "$MANIFEST"
    if wait_api 240; then
      as_root rm -rf "${orig:?}.ka-old" "${cur:?}"
    else
      echo "API server did not come back; switching back to $cur"
      as_root rm -rf "${orig:?}"
      as_root test -e "$orig.ka-old" && as_root mv "$orig.ka-old" "$orig"
      as_root cp "$KA_STATE/etcd.candidate.yaml" "$MANIFEST"
      wait_api 240
    fi
  elif [[ "$cur" == "$orig" ]] && api_up; then
    as_root cp "$BACKUP" "$MANIFEST"
    wait_api 240
  fi
fi

# The restore target, unless the cluster is (still) running from it.
live=$(vol_path "$MANIFEST" etcd-data)
[[ -n "$live" && "${DATADIR%/}" != "$live" ]] && as_root rm -rf "${DATADIR:?}"

kubectl delete namespace "$MARKER" --ignore-not-found --wait=false >/dev/null 2>&1
as_root rm -f "${SNAP:?}"
for b in etcdctl etcdutl; do
  [[ -f "$KA_STATE/installed-$b" ]] && as_root rm -f "/usr/local/bin/$b"
  rm -f "$KA_STATE/installed-$b"
done
for m in $CP_MANIFESTS; do rm -f "$KA_STATE/$m.yaml"; done
rm -f "$KA_STATE/etcd.candidate.yaml"
true
