#!/bin/bash
# variant B（macros + swr）测试第一步：检查本地镜像与设备当前状态（只读）
echo "== 1) 本地镜像信息（WSL 侧）"
ls -la /home/yao14/gauguin/out/boot-apps37-swr.img
sha256sum /home/yao14/gauguin/out/boot-apps37-swr.img
echo "== 2) 设备当前状态"
ssh -o ConnectTimeout=8 root@192.168.0.56 'uptime; cat /proc/loadavg; echo ---; ls -la /root/*.img /root/flash_boot_dd.sh 2>/dev/null'
echo "== 3) 设备 flash_boot_dd.sh 内容"
ssh -o ConnectTimeout=8 root@192.168.0.56 'cat /root/flash_boot_dd.sh'
