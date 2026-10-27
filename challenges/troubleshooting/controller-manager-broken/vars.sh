#!/usr/bin/env bash
# Disruptive challenge: the app and the kind of manifest mistake vary.
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS       inventory payroll notify
choose APP      stock-sync pay-calc mail-relay
number REPLICAS 2 3
# What was broken in /etc/kubernetes/manifests/kube-controller-manager.yaml.
choose BREAK    kubeconfig command
case "$BREAK" in
  kubeconfig) derive BROKEN_TEXT "--kubeconfig=/etc/kubernetes/controller-manager.cfg" ;;
  command)    derive BROKEN_TEXT "kube-controller-manger" ;;
esac
