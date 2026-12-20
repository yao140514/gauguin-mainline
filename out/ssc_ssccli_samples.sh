#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
for s in accelerometer light proximity magnetometer gyroscope; do
  echo "=========== $s ==========="
  timeout 18 ssccli -v --sensor $s --timeout 6 2>&1 | head -18
done
echo "=== crash 总数 =="
dmesg | grep -cE "sensor_process.*crash"
echo SSC_SAMPLES_DONE
'
echo RC=$?
