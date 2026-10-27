#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS          perf-triage ops-watch batch-lab
choose SEL_APP     image-resizer log-parser pdf-render
# Pods are named $SEL_APP-7xk2p / -m9q4t / -c3v8r; one of them is the CPU hog.
choose BURN_SUFFIX 7xk2p m9q4t c3v8r
derive BURNER      "$SEL_APP-$BURN_SUFFIX"
# A Pod with a different label that uses even more CPU (must NOT be the answer).
choose DECOY       metrics-agent cache-warmer
choose FILE        /opt/ka-answers/top-cpu-pod.txt /opt/ka-answers/cpu-hog.txt /root/high-cpu-pod.txt
