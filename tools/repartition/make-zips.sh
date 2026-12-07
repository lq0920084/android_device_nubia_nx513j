#!/bin/sh
# Builds the TWRP repartition zips from system3G.sh and restore-stock.sh.
# Both zips WIPE INTERNAL STORAGE. Flash once, reboot recovery, flash again.
set -e
cd "$(dirname "$0")"
OUT=${1:-.}
for n in system3G restore-stock; do
  d=$(mktemp -d)
  mkdir -p $d/META-INF/com/google/android
  cp $n.sh $d/META-INF/com/google/android/update-binary
  echo "# dummy" > $d/META-INF/com/google/android/updater-script
  rm -f "$OUT/nx513j-repartition-$n-WIPES-DATA.zip"
  (cd $d && zip -qr9 - META-INF) > "$OUT/nx513j-repartition-$n-WIPES-DATA.zip"
  rm -rf $d
  echo "$OUT/nx513j-repartition-$n-WIPES-DATA.zip"
done
