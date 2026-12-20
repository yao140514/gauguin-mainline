#!/bin/bash
cd /home/yao14/gauguin/dl
echo "=== proxy env ==="
env | grep -iE "proxy" | head
echo "=== iio tar 内容 ==="
zcat iio-sensor-proxy.tar.gz 2>/dev/null | head -c 200 | strings | head -5
echo "=== clone 进度 ==="
du -sh /home/yao14/gauguin/hexagonrpcd 2>/dev/null
ls -la /home/yao14/gauguin/hexagonrpcd/.git 2>/dev/null | head
echo "=== 重试 codeload（45s 上限，看 http 码） ==="
curl -sS -o /tmp/hx.tgz -w "http=%{http_code} size=%{size_download} time=%{time_total}\n" \
  --connect-timeout 8 --max-time 45 \
  https://codeload.github.com/linux-msm/hexagonrpcd/tar.gz/refs/heads/master 2>&1 | tail -2
ls -la /tmp/hx.tgz 2>/dev/null
echo "=== 用 github.com archive ==="
curl -sSL -o /tmp/hx2.tgz -w "http=%{http_code} size=%{size_download} time=%{time_total}\n" \
  --connect-timeout 8 --max-time 45 \
  https://github.com/linux-msm/hexagonrpcd/archive/refs/heads/master.tar.gz 2>&1 | tail -2
echo "=== 设备 sensor crash 复查（已开机约2分钟） ==="
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 'uptime; dmesg | grep -cE "sensor_process.*crash"; dmesg | grep -iE "sensor_process|fastrpc.*(err|fail|dma)" | tail -4'
echo NET_TRY_DONE
