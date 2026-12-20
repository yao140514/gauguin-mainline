#!/bin/bash
echo "=== 重启设备 $(date +%T) ==="
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 'sync; reboot' 2>&1 || true
sleep 5
BACK=0
for i in $(seq 1 60); do
  sleep 4
  if timeout 8 ssh -o ConnectTimeout=5 -o BatchMode=yes root@192.168.0.56 'echo SSH_BACK' 2>/dev/null | grep -q SSH_BACK; then
    echo "SSH_BACK $(date +%T) (try $i)"
    BACK=1
    break
  fi
done
[ $BACK -eq 1 ] || { echo "SSH_NOT_BACK"; exit 1; }
echo "=== 开机 20s 后检查 ==="
sleep 20
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
date +%T; uptime
echo "--- fastrpc dev & udev 属性 ---"
ls -la /dev/fastrpc-adsp 2>&1
udevadm info /dev/fastrpc-adsp 2>/dev/null | grep -iE "IIO|SYSTEMD_WANTS"
echo "--- services ---"
systemctl is-active hexagonrpcd-adsp-rootpd hexagonrpcd-adsp-sensorspd iio-sensor-proxy 2>&1
echo "--- crash 总数 ---"
dmesg | grep -cE "sensor_process.*crash"
echo "--- monitor-sensor 6s ---"
timeout 6 monitor-sensor --accel --light --compass --proximity 2>&1 | head -18
echo "--- iio journal ---"
journalctl -u iio-sensor-proxy --since "-2min" --no-pager | tail -8
echo "--- sensorspd journal 摘要 ---"
journalctl -u hexagonrpcd-adsp-sensorspd --since "-2min" --no-pager | sed "s/.*hexagonrpcd\[[0-9]*\]: //" | sort | uniq -c | sort -rn | head -8
echo SSC_REBOOT_VERIFY_DONE
'
echo RC=$?
