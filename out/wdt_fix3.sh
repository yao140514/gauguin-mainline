#!/bin/sh
cp /etc/systemd/system/wdt-feed.service "/etc/systemd/system/wdt-feed.service.bak-old-$(date +%m%d-%H%M%S)" 2>/dev/null
cat > /etc/systemd/system/wdt-feed.service <<'EOS'
[Unit]
Description=Hardware watchdog feeder
[Service]
ExecStart=/bin/sh -c 'exec 3>/dev/watchdog; while true; do echo 1 >&3; sleep 2; done'
Restart=always

[Install]
WantedBy=multi-user.target
EOS
systemctl daemon-reload
systemctl restart wdt-feed.service
sleep 5
grep ExecStart /etc/systemd/system/wdt-feed.service
ls -la /etc/systemd/system/wdt-feed.service
dmesg | tail -4
echo WDTFIX3_DONE
