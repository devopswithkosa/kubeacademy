#!/usr/bin/env bash
# Disruptive challenge: the app and the kind of manifest mistake vary.
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS       dispatch intake fulfilment
choose APP      order-router label-printer quote-engine
number REPLICAS 2 3
# What was broken in /etc/kubernetes/manifests/kube-scheduler.yaml.
choose BREAK    kubeconfig command
case "$BREAK" in
  kubeconfig) derive BROKEN_TEXT "--kubeconfig=/etc/kubernetes/schedular.conf" ;;
  command)    derive BROKEN_TEXT "kube-schedular" ;;
esac
