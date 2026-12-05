#!/bin/sh
# Seed /data on first start, then run Viritin with its ini file on /data.
set -e
mkdir -p /data/config
# A /data written by Retuner keeps its settings in retuner.ini, one written by
# YTuner in ytuner.ini. Carry them across rather than starting from defaults,
# which would look like the config was ignored. Only ytuner.ini was handled at
# first, so a Retuner install upgraded to Viritin silently lost LocalCountry and
# RelayHTTPS. Same precedence as main.go: retuner.ini, then ytuner.ini.
if [ ! -f /data/viritin.ini ]; then
  for old in retuner.ini ytuner.ini; do
    if [ -f "/data/$old" ]; then
      mv "/data/$old" /data/viritin.ini
      echo "Renamed $old to viritin.ini in /data."
      break
    fi
  done
fi
[ -f /data/viritin.ini ] || cp /opt/viritin/defaults/viritin.ini /data/viritin.ini
for f in /opt/viritin/defaults/config/*; do
  [ -e "/data/config/${f##*/}" ] || cp "$f" /data/config/
done
ln -sf /data/viritin.ini /opt/viritin/viritin.ini
cd /opt/viritin
exec ./viritin
