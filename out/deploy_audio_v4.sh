#!/bin/bash
set -e
echo "=== 设备上部署回滚保险 + 确认 stable 镜像 ==="
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
ls -la /root/boot-apps39-fastrpc.img
sha256sum /root/boot-apps39-fastrpc.img | cut -c1-16
cat > /root/audio_guard.sh <<"EOF"
#!/bin/sh
C=/root/.audio_boots
G=/root/.audio_guard
[ -f "$G" ] || exit 0
[ -f /root/.audio_alive ] && exit 0
n=$(cat $C 2>/dev/null || echo 0)
n=$((n+1))
echo $n > $C
echo "$(date +%T) boot#$n uptime=$(cut -d\" \" -f1 /proc/uptime 2>/dev/null)" >> /root/audio_guard.log
if [ "$n" -ge 2 ]; then
  echo "ROLLBACK $(date +%T)" >> /root/audio_guard.log
  dd if=/root/boot-apps39-fastrpc.img of=/dev/sde55 bs=4M conv=fsync status=none
  sync
  echo "ROLLED_BACK $(date +%T)" >> /root/audio_guard.log
  rm -f "$G" /root/.audio_alive
  systemctl disable audio-guard.service >/dev/null 2>&1 || true
  sync
  reboot -f
fi
exit 0
EOF
chmod +x /root/audio_guard.sh
cat > /etc/systemd/system/audio-guard.service <<EOF
[Unit]
Description=Audio test rollback guard
After=local-fs.target
Before=multi-user.target

[Service]
Type=oneshot
ExecStart=/bin/sh /root/audio_guard.sh
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable audio-guard.service 2>&1 | tail -1
touch /root/.audio_guard
echo 0 > /root/.audio_boots
rm -f /root/.audio_alive /root/audio_guard.log
echo GUARD_READY
'
echo "=== 上传 v4 内核并刷机 $(date +%T) ==="
scp -o ConnectTimeout=10 /home/yao14/gauguin/out/boot.img root@192.168.0.56:/root/boot-apps41-audio-v4.img
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 'sha256sum /root/boot-apps41-audio-v4.img'
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 'sh /root/flash_boot_dd.sh /root/boot-apps41-audio-v4.img && sync && reboot' 2>&1 || true
echo DEPLOY_V4_DONE
