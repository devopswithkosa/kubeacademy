#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

F="$HOME/etcd-members.txt"
check    "~/etcd-members.txt exists and is not empty"  test -s "$F"
check_sh "It lists the etcd member $(ka_controlplane)" 'grep -q "$(ka_controlplane)" "$F"'
check_sh "It shows the member is started" 'grep -q "started" "$F"'

checks_done
