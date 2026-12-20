#!/bin/bash
# 上传 variant B 镜像到设备并校验 sha256
set -e
echo "== 1) scp 上传 boot-apps37-swr.img（50MB）=="
time scp -o ConnectTimeout=10 /home/yao14/gauguin/out/boot-apps37-swr.img root@192.168.0.56:/root/
echo "== 2) 设备端 sha256 校验（应为 1dda131c...e166）=="
ssh -o ConnectTimeout=8 root@192.168.0.56 'ls -la /root/boot-apps37-swr.img; sha256sum /root/boot-apps37-swr.img; cat /proc/loadavg'
echo "UPLOAD_DONE"
