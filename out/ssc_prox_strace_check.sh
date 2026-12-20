#!/bin/bash
sleep 3
timeout 15 ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 '
date +%T; uptime
echo "=== service ==="
systemctl is-active hexagonrpcd-adsp-sensorspd hexagonrpcd-adsp-rootpd iio-sensor-proxy
echo "=== processes ==="
pgrep -fa "hexagonrpcd|strace" | head -8
echo "=== strace 文件 ==="
ls -la /tmp/sensorspd.strace /tmp/sensorspd.verbose.log 2>&1
echo "=== sensor/adux 文件访问 ==="
grep -oE "\"[^\"]*(sensors|adux|registry|prox)[^\"]*\"" /tmp/sensorspd.strace 2>/dev/null | sort | uniq -c | sort -rn | head -40
echo "=== verbose 尾部 ==="
tail -20 /tmp/sensorspd.verbose.log 2>/dev/null
echo STRACE_CHECK_DONE
' 2>&1 | head -60
echo RC=$?
