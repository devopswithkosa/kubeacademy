#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

export ETCDCTL_API=3
check "etcdctl is installed"   command -v etcdctl
check "etcdctl version runs"   etcdctl version

checks_done
