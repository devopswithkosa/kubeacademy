#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose NS     media assets gallery
choose DEPLOY thumbnailer resizer previewer
# The image the release should use, and the typo that was deployed instead.
choose VARIANT 1 2 3 4
case "$VARIANT" in
  1) derive IMAGE nginx:1.27-alpine; derive BAD_IMAGE nginx:1.27-alpne ;;
  2) derive IMAGE nginx:1.27-alpine; derive BAD_IMAGE ngnix:1.27-alpine ;;
  3) derive IMAGE nginx:1.27-alpine; derive BAD_IMAGE nginx:1.72-alpine ;;
  4) derive IMAGE httpd:2.4-alpine;  derive BAD_IMAGE httpd:2.4-aplpine ;;
esac
