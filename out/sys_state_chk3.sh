#!/bin/sh
echo "=== wdt-feed.service ==="; cat /etc/systemd/system/wdt-feed.service 2>&1
echo "=== wdt-feed status ==="; systemctl status wdt-feed --no-pager 2>&1 | head -14
echo "=== wait-iio-accel ==="; cat /usr/local/bin/wait-iio-accel 2>&1
echo "=== iio devices ==="; ls /sys/bus/iio/devices/ 2>&1; ls -l /dev/iio* 2>&1
for d in /sys/bus/iio/devices/iio:device*; do echo "$d name=$(cat $d/name 2>/dev/null)"; done 2>/dev/null
echo "=== phosh.service ==="; systemctl cat phosh.service --no-pager 2>&1 | head -40
echo "=== journal -u phosh last ==="; journalctl -u phosh -n 12 --no-pager 2>&1 | tail -12
echo "=== timers/services custom ==="; ls /etc/systemd/system/ | head -40
echo "=== sensors services ==="; systemctl list-units --no-pager 2>/dev/null | grep -iE "iio|sensor|ssc|i2c|accel|phosh" | head -15
echo DONE3
