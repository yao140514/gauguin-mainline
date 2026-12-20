#!/bin/sh
sleep 6
echo "=== dmesg tail ==="; dmesg | tail -6
echo "=== watchdog msg total ==="; dmesg | grep -c "watchdog did not stop"
echo "=== iio drop-in ==="; cat /etc/systemd/system/iio-sensor-proxy.service.d/after-hexagon.conf
echo "=== phosh drop-ins ==="; for f in /etc/systemd/system/phosh.service.d/*; do echo "--- $f"; cat $f; done
echo "=== wdt-feed status ==="; systemctl status wdt-feed --no-pager 2>&1 | head -8
echo CHECK3_DONE
