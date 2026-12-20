#!/bin/bash
echo "=== WSL 磁盘空间 ==="
df -h /home/yao14 /mnt/c /tmp | head
echo "=== lpunpack/lpdump 工具 ==="
which lpunpack lpdump simg2img 2>/dev/null || echo "no lpunpack tools"
python3 -c "import inspect; print('py ok')"
echo "=== apt 是否有 lpunpack ==="
apt-cache policy lpunpack lpdump android-sdk-libsparse-utils 2>/dev/null | head -20
echo "=== 设备端打包 persist sensors 内容 ==="
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
mkdir -p /mnt/probe23
mount -o ro /dev/sda23 /mnt/probe23 || exit 1
echo "--- sensors 目录树 ---"
find /mnt/probe23/sensors -maxdepth 3 | head -40
echo "--- 大小 ---"
du -sh /mnt/probe23/sensors
umount /mnt/probe23
'
echo WSL_TOOLS_DONE
