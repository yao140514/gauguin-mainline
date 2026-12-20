#!/bin/sh
# 查看 modem 相关 systemd 单元与启动顺序
echo "=== units ==="
systemctl list-unit-files 2>/dev/null | grep -iE 'modem|rmtfs|pd-mapper|tqftpserv|pd_mapper' | head -20
echo "=== modem-start unit ==="
for u in modem-start modem-start.service; do systemctl cat $u 2>/dev/null | head -20; done
echo "=== enabled? ==="
systemctl is-enabled rmtfs pd-mapper tqftpserv modem-start 2>&1
echo "=== boot dmesg ordering ==="
dmesg | grep -iE 'remoteproc1|ipa.*modem' | head -8
