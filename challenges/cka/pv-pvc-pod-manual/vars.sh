#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/vars.sh"

choose BASE        archive records reports
derive NS          "$BASE-store"
derive PV          "pv-$BASE"
choose PVC         "$BASE-claim" "$BASE-data"
choose POD         "$BASE-writer" "$BASE-app"
choose HOST_DIR    "/mnt/disks/$BASE" "/mnt/data/$BASE" "/srv/volumes/$BASE"
choose SC_NAME     manual local-manual static-hostpath
choose SIZE        100Mi 200Mi 256Mi
choose ACCESS_MODE ReadWriteOnce ReadWriteMany
choose MOUNT       /data /var/archive
choose FILE_NAME   hello.txt marker.txt
derive FILE_TEXT   "written-by-$POD"
