#!/usr/bin/env bash
# Optional: picks the names/values for one variant of this challenge. Delete it if the challenge
# has no variants. Values are exported to every script and fill {{NAME}} in the markdown files.
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS       __ID__ __ID__-team __ID__-prod
number REPLICAS 2 4
