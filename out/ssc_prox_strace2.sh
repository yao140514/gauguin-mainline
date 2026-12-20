#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== 清理残留并恢复服务 ==="
systemctl stop hexagonrpcd-adsp-sensorspd hexagonrpcd-adsp-rootpd 2>/dev/null
pkill -x hexagonrpcd 2>/dev/null
sleep 1
systemctl start hexagonrpcd-adsp-rootpd
sleep 1
systemctl start hexagonrpcd-adsp-sensorspd
sleep 3
systemctl is-active hexagonrpcd-adsp-rootpd hexagonrpcd-adsp-sensorspd
echo "=== systemd-run strace 测试 ==="
systemctl stop hexagonrpcd-adsp-sensorspd
sleep 1
pkill -x hexagonrpcd 2>/dev/null
pkill -x strace 2>/dev/null
sleep 1
rm -f /tmp/sensorspd.strace
systemd-run --unit=hexagonrpcd-strace --uid=fastrpc --gid=fastrpc -p Type=simple \
  /usr/bin/strace -f -e trace=openat -s 200 -o /tmp/sensorspd.strace \
  /usr/local/bin/hexagonrpcd -f /dev/fastrpc-adsp -d adsp -s -O /var/lib/hexagonrpcd/overlay 2>&1 | tail -2
sleep 4
systemctl is-active hexagonrpcd-strace
echo "=== 触发 proximity 查询 ==="
timeout 15 ssccli --sensor proximity --timeout 4 2>&1 | grep -v Qrtr | head -3
sleep 1
systemctl stop hexagonrpcd-strace 2>/dev/null
sleep 1
echo "=== strace 大小 ==="
ls -la /tmp/sensorspd.strace
echo "=== 访问的 sensors/adux/registry 文件 ==="
grep -oE "\"[^\"]*(sensors|adux|registry|prox)[^\"]*\"" /tmp/sensorspd.strace | sort | uniq -c | sort -rn | head -40
echo "=== 全部 openat 去重 top30 ==="
grep -oE "openat\([^)]*\)" /tmp/sensorspd.strace | sed "s/openat(AT_FDCWD, //" | sort | uniq -c | sort -rn | head -30
echo "=== 恢复服务 ==="
pkill -x hexagonrpcd 2>/dev/null
pkill -x strace 2>/dev/null
systemctl start hexagonrpcd-adsp-rootpd
sleep 1
systemctl start hexagonrpcd-adsp-sensorspd
sleep 3
systemctl is-active hexagonrpcd-adsp-rootpd hexagonrpcd-adsp-sensorspd iio-sensor-proxy
echo PROX_STRACE2_DONE
'
echo RC=$?
