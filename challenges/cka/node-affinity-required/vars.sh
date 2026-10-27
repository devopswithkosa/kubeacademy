#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS        media-encoding search-index batch-compute
choose APP       encoder indexer cruncher
choose LABEL_KEY disktype storage-tier
choose LABEL_VAL ssd nvme
number REPLICAS  2 3
