#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== 停 sensorspd 与 ADSP ==="
systemctl stop hexagonrpcd-adsp-sensorspd
pkill -x hexagonrpcd 2>/dev/null
sleep 1
echo stop > /sys/class/remoteproc/remoteproc0/state
sleep 2
cat /sys/class/remoteproc/remoteproc0/state
echo "=== 启动 strace 版 sensorspd（自动重启） ==="
rm -f /tmp/sensorspd.strace
systemd-run --unit=hexagonrpcd-strace --uid=fastrpc --gid=fastrpc -p Type=simple -p Restart=always -p RestartSec=1 \
  /usr/bin/strace -f -e trace=openat -s 200 -o /tmp/sensorspd.strace \
  /usr/local/bin/hexagonrpcd -f /dev/fastrpc-adsp -d adsp -s -O /var/lib/hexagonrpcd/overlay 2>&1 | tail -1
sleep 2
echo "=== 启动 ADSP ==="
echo start > /sys/class/remoteproc/remoteproc0/state
sleep 12
echo "ADSP state=$(cat /sys/class/remoteproc/remoteproc0/state) strace=$(systemctl is-active hexagonrpcd-strace)"
echo "=== 触发 proximity 查询 ==="
timeout 12 ssccli --sensor proximity --timeout 4 2>&1 | grep -v Qrtr | head -3
sleep 1
echo "=== 停止 strace 单元 ==="
systemctl stop hexagonrpcd-strace 2>/dev/null
sleep 1
ls -la /tmp/sensorspd.strace
echo "=== 访问的 sensors/adux/registry 文件 ==="
grep -oE "\"[^\"]*\"" /tmp/sensorspd.strace | grep -E "sensors|adux|registry|socinfo|sns_reg|acdb" | sort | uniq -c | sort -rn | head -50
echo "=== openat 全量去重 top 50 ==="
grep -oE "openat\(AT_FDCWD, \"[^\"]*\"" /tmp/sensorspd.strace | sed "s/openat(AT_FDCWD, //" | sort | uniq -c | sort -rn | head -50
echo "=== 恢复 sensorspd 服务 ==="
pkill -x strace 2>/dev/null
pkill -x hexagonrpcd 2>/dev/null
systemctl start hexagonrpcd-adsp-rootpd
sleep 1
systemctl start hexagonrpcd-adsp-sensorspd
sleep 2
systemctl start iio-sensor-proxy 2>/dev/null
systemctl is-active hexagonrpcd-adsp-rootpd hexagonrpcd-adsp-sensorspd iio-sensor-proxy
echo "=== crash 总数 ==="
dmesg | grep -cE "sensor_process.*crash"
uptime
echo PROX_ADSP_STRACE_DONE
'
echo RC=$?
