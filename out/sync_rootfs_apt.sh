#!/bin/bash
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56"
T=/home/yao14/gauguin/tmp/rootfs_sync
R=/home/yao14/gauguin/ubuntu/root
mkdir -p $T
$SSH 'cat /etc/resolv.conf' > $T/resolv.conf
$SSH 'cat /etc/apt/sources.list.d/ubuntu.sources' > $T/ubuntu.sources
echo "=== device files ==="
cat $T/resolv.conf
grep -n "URIs\|Suites" $T/ubuntu.sources
if [ -d "$R/etc" ]; then
  sudo cp $T/resolv.conf $R/etc/resolv.conf
  sudo cp $T/ubuntu.sources $R/etc/apt/sources.list.d/ubuntu.sources
  echo SYNC_APT_OK
fi
cp $T/resolv.conf /mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out/resolv.conf.device
cp $T/ubuntu.sources /mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out/ubuntu.sources.device
echo "=== WSL speed: with proxy ==="
curl -s -o /dev/null -m 15 -w "http=%{http_code} total=%{time_total} speed=%{speed_download}\n" http://mirrors.tuna.tsinghua.edu.cn/ubuntu/dists/jammy/Release
echo "=== WSL speed: without proxy ==="
env -u http_proxy -u https_proxy -u HTTP_PROXY -u HTTPS_PROXY curl -s -o /dev/null -m 15 -w "http=%{http_code} total=%{time_total} speed=%{speed_download}\n" http://mirrors.tuna.tsinghua.edu.cn/ubuntu/dists/jammy/Release
echo DONE_APT_SYNC
