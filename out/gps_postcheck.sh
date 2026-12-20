#!/bin/sh
sleep 35
echo "=== services ==="
systemctl is-active ModemManager qmi-loc-gan.service
echo "=== qmi-loc-gan journal ==="
journalctl -u qmi-loc-gan --no-pager -n 15
echo "=== gpsfix ==="
gpsfix
echo "=== modem ==="
mmcli -m 0 2>&1 | grep -E "state:|access tech|signal quality|packet service" | head -4
echo "=== mm journal errors? ==="
journalctl -u ModemManager --no-pager --since "-3 minutes" 2>/dev/null | grep -E "<(wrn|err)>" | tail -5
echo "=== normal user tools ==="
ls -l /usr/local/bin/qmi-loc-gan.py /usr/local/bin/gpsfix /etc/systemd/system/qmi-loc-gan.service /etc/systemd/system/ModemManager.service.d/
echo "=== DONE ==="
