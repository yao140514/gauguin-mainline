#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
which strace >/dev/null 2>&1 || { export DEBIAN_FRONTEND=noninteractive; apt-get install -y -qq --no-install-recommends strace 2>&1 | tail -1; }
systemctl stop hexagonrpcd-adsp-sensorspd
sleep 1
rm -f /tmp/sensorspd.strace
setsid runuser -u fastrpc -- strace -f -e trace=openat -s 200 -o /tmp/sensorspd.strace /usr/local/bin/hexagonrpcd -f /dev/fastrpc-adsp -d adsp -s -O /var/lib/hexagonrpcd/overlay > /tmp/sensorspd.verbose.log 2>&1 &
SPID=$!
sleep 4
echo "=== 触发 proximity 查询 ==="
timeout 15 ssccli --sensor proximity --timeout 4 2>&1 | grep -v Qrtr | head -3
sleep 1
kill $SPID 2>/dev/null
pkill -f "strace -f -e trace=openat" 2>/dev/null
sleep 1
echo "=== strace 中 sensor/registry/adux 文件访问 ==="
grep -oE "\"[^\"]*(sensors|adux|registry|prox)[^\"]*\"" /tmp/sensorspd.strace | sort | uniq -c | sort -rn | head -40
echo "=== verbose 日志（hexagonrpcd 输出） ==="
tail -20 /tmp/sensorspd.verbose.log
echo "=== 重启服务 ==="
systemctl start hexagonrpcd-adsp-sensorspd
sleep 3
systemctl is-active hexagonrpcd-adsp-sensorspd
echo PROX_STRACE_DONE
'
echo RC=$?
