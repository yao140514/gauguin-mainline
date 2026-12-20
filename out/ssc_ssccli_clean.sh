#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
for s in accelerometer light proximity; do
  echo "=========== $s ==========="
  timeout 25 ssccli --sensor $s --timeout 8 2>&1 | grep -v "Qrtr-DEBUG" | head -25
  echo "rc=$?"
done
echo "=== crash 总数 =="
dmesg | grep -cE "sensor_process.*crash"
echo === 最近 sensorspd 日志 ===
journalctl -u hexagonrpcd-adsp-sensorspd --since "-2min" --no-pager | tail -5
echo SSC_CLEAN_DONE
'
echo RC=$?
