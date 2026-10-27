#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

L='{.metadata.labels.pod-security\.kubernetes\.io/'
check_eq "warn=restricted"  restricted jp namespace/psa-lab "" "${L}warn}"
check_eq "audit=restricted" restricted jp namespace/psa-lab "" "${L}audit}"

checks_done
