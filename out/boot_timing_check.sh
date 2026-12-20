#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== volkey 监听日志 ==="
tail -12 /root/volkey_test.log 2>/dev/null
echo "=== uptime ==="
uptime
echo "=== systemd-analyze ==="
systemd-analyze 2>&1 | head -6
echo "=== blame top 15 ==="
systemd-analyze blame --no-pager 2>&1 | head -15
echo "=== critical-chain ==="
systemd-analyze critical-chain --no-pager 2>&1 | head -22
echo "=== 关键服务时间轴 ==="
journalctl -b --no-pager -o short-iso 2>/dev/null | grep -E "rmtfs|tqftpserv|modem-start|gauguin-modem-uim|ModemManager|NetworkManager|wpa_supplicant|State is connected|associated|qmapmux" | head -40
echo "=== dmesg 关键点 ==="
dmesg | grep -iE "remote processor.*up|powering up|Booting fw image|ath10k.*firmware|modem is available|received modem" | head -20
echo BOOT_TIMING_DONE
' 2>&1
echo "SCRIPT_RC=$?"
