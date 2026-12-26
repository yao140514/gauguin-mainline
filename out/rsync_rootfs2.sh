#!/bin/bash
SRC=root@192.168.0.56:/
DST=/home/yao14/gauguin/tmp/rootfs_unpack
LOG=/home/yao14/gauguin/tmp/rsync_root2.log
mkdir -p "$DST"
echo "=== rsync rootfs2 start (exclude libxul.so) $(date) ===" > "$LOG"
for i in $(seq 1 30); do
  echo "=== attempt $i $(date) ===" >> "$LOG"
  sudo nice -n 10 rsync -aH --numeric-ids --partial -v --stats \
    -e "ssh -i /home/yao14/.ssh/id_ed25519 -o ConnectTimeout=10 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o BatchMode=yes -o ServerAliveInterval=15 -o ServerAliveCountMax=4" \
    --rsync-path="nice -n 19 ionice -c 3 rsync" --bwlimit=2500 \
    --exclude=/proc --exclude=/sys --exclude=/dev --exclude=/run --exclude=/tmp --exclude=/mnt --exclude=/media --exclude=/lost+found \
    --exclude=/etc/shadow --exclude=/etc/netplan --exclude=/etc/NetworkManager/system-connections --exclude=/root/.ssh \
    --exclude=/usr/lib/firefox/libxul.so \
    "$SRC" "$DST/" >> "$LOG" 2>&1
  rc=$?
  echo "" >> "$LOG"
  echo "=== attempt $i rc=$rc $(date) ===" >> "$LOG"
  if [ $rc -eq 0 ] || [ $rc -eq 24 ]; then
    echo "RSYNC_DONE rc=$rc $(date)" >> "$LOG"
    exit 0
  fi
  sleep 15
done
echo "RSYNC_GIVEUP $(date)" >> "$LOG"
exit 1
