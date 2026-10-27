#!/usr/bin/env bash
# Helpers for a challenge's vars.sh, which picks the names and values of one variant.
#
#   #!/usr/bin/env bash
#   source "${KA_LIB:?run via ./lab}/vars.sh"
#   choose NS       billing payments ledger      # one of these
#   number REPLICAS 2 4                          # integer in [2, 4]
#   derive DEPLOY   "$NS-api"                    # built from earlier values
#   fixed  IMAGE    nginx:1.27-alpine            # constant (still usable as {{IMAGE}})
#
# Every helper sets a shell variable AND prints NAME=value. The engine saves the output, exports
# the values to setup/validate/solve/cleanup.sh, and replaces {{NAME}} in task.md, hints.md and
# solution.md. KA_SEED makes a variant reproducible (exam seeds replay the same values).
#
# The helpers avoid subshells on purpose: bash reseeds $RANDOM inside $(...), which would
# break reproducibility.

RANDOM=${KA_SEED:-$RANDOM}

_ka_var_out() { printf '%s=%q\n' "$1" "$2"; }

choose() {
  local name="$1"; shift
  local -a options=("$@")
  printf -v "$name" '%s' "${options[RANDOM % ${#options[@]}]}"
  _ka_var_out "$name" "${!name}"
}

number() {
  local name="$1" lo="$2" hi="$3"
  printf -v "$name" '%s' $(( lo + RANDOM % (hi - lo + 1) ))
  _ka_var_out "$name" "${!name}"
}

derive() {
  printf -v "$1" '%s' "$2"
  _ka_var_out "$1" "$2"
}

fixed() { derive "$@"; }
