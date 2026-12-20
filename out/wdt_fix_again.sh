#!/bin/sh
# 重新写 wdt-feed.service（fd 常开版）+ 重启并确认刷屏停止
TS=$(date +%m%d-%H%M%S)
cp /etc/systemd/system/wdt-feed.service "/etc/systemd/system/wdt-feed.service.bak2-$TS"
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
echo "=== service ==="; systemctl is-active wdt-feed.service; ps auxww | grep "echo 1" | grep -v grep | head -2
echo "=== dmesg tail ==="; dmesg | tail -5
echo WDT_FIX2_DONE
