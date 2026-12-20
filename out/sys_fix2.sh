#!/bin/sh
echo "=== restart phosh ==="
systemctl reset-failed phosh.service 2>/dev/null
systemctl restart phosh.service
sleep 4
systemctl is-active phosh.service
journalctl -u phosh -n 8 --no-pager | tail -8
loginctl list-sessions --no-pager | head -6
echo "=== fix wdt-feed (keep fd open, stop spam) ==="
cp /etc/systemd/system/wdt-feed.service /etc/systemd/system/wdt-feed.service.bak-$(date +%m%d-%H%M%S)
cat > /etc/systemd/system/wdt-feed.service <<'EOF'
[Unit]
Description=Hardware watchdog feeder
[Service]
ExecStart=/bin/sh -c 'exec 3>/dev/watchdog; while true; do echo 1 >&3; sleep 2; done'
Restart=always
[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl restart wdt-feed.service
sleep 8
systemctl is-active wdt-feed.service
echo "=== dmesg tail ==="; dmesg | tail -6
echo "=== iio state ==="; busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy HasAccelerometer 2>&1
echo FIX2_DONE
