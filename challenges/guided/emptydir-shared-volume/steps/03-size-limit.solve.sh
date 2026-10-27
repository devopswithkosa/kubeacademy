#!/usr/bin/env bash
set -euo pipefail
source "${KA_LIB:?run via ./lab}/k8s.sh"

# dd fails with "No space left on device" once the 64Mi tmpfs is full: that's expected.
kubectl -n emptydir-lab exec ramdisk -- dd if=/dev/zero of=/cache/big bs=1M count=100 || true
