#!/bin/bash
set -e
WS=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01
echo "=== 上传 audiodiag.py ==="
scp -o ConnectTimeout=10 $WS/out/audiodiag.py root@192.168.0.56:/root/audiodiag.py
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
cat > /etc/systemd/system/audiodiag.service <<EOF
[Unit]
Description=gauguin audio diagnostic logger
After=local-fs.target

[Service]
Type=simple
ExecStart=/usr/bin/python3 /root/audiodiag.py

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable audiodiag.service 2>&1 | tail -1
rm -f /root/audiodiag.log
echo AUDIODIAG_READY
'
echo "=== 上传 variant-b 内核 ==="
scp -o ConnectTimeout=10 /home/yao14/gauguin/out/boot.img root@192.168.0.56:/root/boot-apps40-audio-varb.img
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 'sha256sum /root/boot-apps40-audio-varb.img'
echo "=== 刷机并重启 $(date +%T) ==="
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 'sh /root/flash_boot_dd.sh /root/boot-apps40-audio-varb.img && sync && reboot' 2>&1 || true
echo DEPLOY_AUDIO_VARB_DONE
