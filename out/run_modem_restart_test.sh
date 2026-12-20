#!/bin/bash
# WSL 驱动：上传设备端脚本、nohup 启动、轮询日志
cd /mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out
sed -i 's/\r$//' modem_restart_test_device.sh
scp -o ConnectTimeout=8 modem_restart_test_device.sh root@192.168.0.56:/root/modem_restart_test.sh
ssh -o ConnectTimeout=8 root@192.168.0.56 'sed -i "s/\r$//" /root/modem_restart_test.sh; nohup sh /root/modem_restart_test.sh > /root/modem_restart_test.log 2>&1 < /dev/null & echo STARTED_PID=$!'
echo "=== 轮询日志（最多 75s）==="
for i in $(seq 1 15); do
  sleep 5
  echo "---- $(date +%T) ----"
  ssh -o ConnectTimeout=4 -o BatchMode=yes root@192.168.0.56 'cat /root/modem_restart_test.log 2>/dev/null' 2>&1 || echo "(ssh 暂不可用)"
  if ssh -o ConnectTimeout=4 -o BatchMode=yes root@192.168.0.56 'grep -q "===== done" /root/modem_restart_test.log 2>/dev/null' 2>/dev/null; then
    echo "=== 脚本已完成 ==="
    break
  fi
done
echo "DRIVER_DONE"
