#!/usr/bin/env bash
# Shared helpers for this challenge's scripts: source "$CHALLENGE_DIR/etcd-common.sh"
declare -F on_node >/dev/null || source "${KA_LIB:?run via ./lab}/k8s.sh"

MANIFEST_DIR=/etc/kubernetes/manifests
MANIFEST=$MANIFEST_DIR/etcd.yaml
CP_MANIFESTS="etcd kube-apiserver kube-controller-manager kube-scheduler"

# vol_path <manifest> <volume-name>: hostPath.path of that volume (kubeadm-style YAML).
vol_path() {
  as_root awk -v want="$2" '
    function flush() { if (n == want && p != "") { print p; found = 1 } n = ""; p = "" }
    /^  volumes:/ { v = 1; next }
    v && /^  [A-Za-z]/ { flush(); v = 0 }
    v && /^  - / { flush() }
    v && /^ +(- )?name:/ { s = $0; sub(/.*name:[ ]*/, "", s); gsub(/["\047 ]/, "", s); n = s }
    v && /^ +(- )?path:/ { s = $0; sub(/.*path:[ ]*/, "", s); gsub(/["\047 ]/, "", s); sub(/\/$/, "", s); p = s }
    END { if (v) flush() }
  ' "$1" 2>/dev/null | head -1
}

etcd_running() {
  as_root crictl ps -q --name '^etcd$' 2>/dev/null | grep -q .
}

# Host directory the running etcd Pod really uses: the hostPath of the volume mounted at --data-dir.
pod_hostdir() {
  local pod dd vol
  pod="pod/etcd-$(ka_controlplane)"
  dd=$(kubectl -n kube-system get "$pod" -o jsonpath='{.spec.containers[0].command}' 2>/dev/null |
    grep -o -- '--data-dir=[^",]*' | head -1 | cut -d= -f2)
  dd=${dd%/}
  vol=$(kubectl -n kube-system get "$pod" \
    -o jsonpath='{range .spec.containers[0].volumeMounts[*]}{.name}={.mountPath}{"\n"}{end}' 2>/dev/null |
    awk -F= -v d="$dd" '{ m = $2; sub(/\/$/, "", m) } m == d { print $1; exit }')
  kubectl -n kube-system get "$pod" \
    -o jsonpath='{range .spec.volumes[*]}{.name}={.hostPath.path}{"\n"}{end}' 2>/dev/null |
    awk -F= -v v="$vol" '$1 == v { p = $2; sub(/\/$/, "", p); print p; exit }'
}

etcd_pod_ready() {
  [[ "$(kubectl -n kube-system get "pod/etcd-$(ka_controlplane)" \
    -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null)" == True ]]
}

# Install etcdctl/etcdutl matching the running etcd image, only when missing.
ensure_etcd_tools() {
  command -v etcdctl >/dev/null 2>&1 && command -v etcdutl >/dev/null 2>&1 && return 0
  local ver arch tmp b
  ver=$(as_root sed -n 's/.*image:.*etcd:v\{0,1\}\([0-9][0-9.]*[0-9]\).*/\1/p' "$MANIFEST" | head -1)
  [[ -n "$ver" ]] || { echo "cannot read the etcd version from $MANIFEST"; return 1; }
  case "$(uname -m)" in
    x86_64|amd64) arch=amd64 ;;
    aarch64|arm64) arch=arm64 ;;
    *) echo "unsupported architecture $(uname -m)"; return 1 ;;
  esac
  tmp=$(mktemp -d)
  echo "installing etcdctl/etcdutl v$ver ..."
  curl -fsSL "https://github.com/etcd-io/etcd/releases/download/v$ver/etcd-v$ver-linux-$arch.tar.gz" |
    tar xz -C "$tmp" --strip-components=1
  for b in etcdctl etcdutl; do
    if ! command -v "$b" >/dev/null 2>&1 && [[ -f "$tmp/$b" ]]; then
      as_root install -m 0755 "$tmp/$b" "/usr/local/bin/$b"
      touch "$KA_STATE/installed-$b"
    fi
  done
  rm -rf "$tmp"
}
