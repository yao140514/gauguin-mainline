#!/bin/sh
echo "=== wdt files ==="
ls -l /etc/systemd/system/wdt-feed.service* /usr/lib/systemd/system/wdt-feed.service /lib/systemd/system/wdt-feed.service 2>&1
echo "--- /etc content:"; head -8 /etc/systemd/system/wdt-feed.service
echo "--- systemctl cat:"; systemctl cat wdt-feed.service 2>&1 | head -16
echo "--- root mount:"; mount | grep -E " on / | on /etc " | head -3
echo "--- other persisted files:"
ls -l /usr/local/bin/spk-route-on.sh /etc/systemd/system/spk-route.service /usr/local/bin/wait-ssc /usr/local/bin/spk-play 2>&1
ls -l /etc/systemd/system/iio-sensor-proxy.service.d/after-hexagon.conf 2>&1
cat /etc/systemd/system/phosh.service.d/wait-iio.conf 2>&1
echo "--- wdt refs:"; grep -rln "wdt-feed" /etc/systemd/system /usr/local/bin /etc/init.d 2>/dev/null | head
echo "--- uptime/boot:"; uptime; cat /proc/stat | grep btime
echo CHKWDT_DONE
