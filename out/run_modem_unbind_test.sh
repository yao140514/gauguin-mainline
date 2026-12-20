#!/bin/bash
# WSL 驱动：上传 unbind/bind 测试脚本、nohup 运行、轮询日志
cd /mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out
sed -i 's/\r$//' modem_unbind_test_device.sh
scp -o ConnectTimeout=8 modem_unbind_test_device.sh root@192.168.0.56:/root/modem_unbind_test.sh
ssh -o ConnectTimeout=8 root@192.168.0.56 'sed -i "s/\r$//" /root/modem_unbind_test.sh; nohup sh /root/modem_unbind_test.sh > /root/modem_unbind_test.log 2>&1 < /dev/null & echo STARTED_PID=$!'
echo "=== 轮询日志（最多 90s）==="
for i in $(seq 1 18); do
  sleep 5
  echo "---- $(date +%T) ----"
  ssh -o ConnectTimeout=4 -o BatchMode=yes root@192.168.0.56 'cat /root/modem_unbind_test.log 2>/dev/null' 2>&1 || echo "(ssh 暂不可用)"
  if ssh -o ConnectTimeout=4 -o BatchMode=yes root@192.168.0.56 'grep -q "===== done" /root/modem_unbind_test.log 2>/dev/null' 2>/dev/null; then
    echo "=== 脚本已完成 ==="
    break
  fi
done
echo "DRIVER_DONE"
