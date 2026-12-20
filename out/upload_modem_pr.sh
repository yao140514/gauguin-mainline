#!/bin/bash
# 打包 modem_pr 并上传设备 -> /lib/firmware/qcom/modem_pr
set -e
cd /home/yao14/gauguin
tar czf /tmp/modem_pr.tar.gz -C modem_pr_dump .
ls -la /tmp/modem_pr.tar.gz
scp -o ConnectTimeout=10 /tmp/modem_pr.tar.gz root@192.168.0.56:/root/modem_pr.tar.gz
ssh -o ConnectTimeout=10 root@192.168.0.56 '
mkdir -p /lib/firmware/qcom/modem_pr
tar xzf /root/modem_pr.tar.gz -C /lib/firmware/qcom/modem_pr
echo "=== 解压结果 ==="
ls -la /lib/firmware/qcom/modem_pr | head -10
du -sh /lib/firmware/qcom/modem_pr
find /lib/firmware/qcom/modem_pr -type f | wc -l
'
echo "UPLOAD_MODEM_PR_DONE"
