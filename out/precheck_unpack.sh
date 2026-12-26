#!/bin/bash
D=/home/yao14/gauguin/tmp/rootfs_unpack
echo "=== counts (reg/dir/link/special) ==="
sudo find $D -type f | wc -l
sudo find $D -type d | wc -l
sudo find $D -type l | wc -l
sudo find $D ! -type f ! -type d ! -type l -printf '%y %p\n' | head -10
echo "=== rsync tmp leftovers ==="
sudo find $D \( -name '.~tmp~' -o -name '.libxul.so.*' -o -name '*.XXXXXX' \) 2>/dev/null | head -10
echo "=== excluded paths (expect absent) ==="
for p in etc/shadow etc/netplan etc/NetworkManager/system-connections root/.ssh home/gauguin/.ssh root/fxdl; do
  printf "%s: " "$p"
  if sudo test -e "$D/$p"; then echo EXISTS; else echo absent; fi
done
echo "=== perms ==="
sudo stat -c '%U:%G %a %s %n' $D/usr/bin/sudo $D/etc/passwd $D/usr/bin/bash $D/usr/lib/firefox/libxul.so $D/etc/sudoers
echo "=== histories ==="
sudo ls -la $D/root/.bash_history $D/home/gauguin/.bash_history $D/root/.zsh_history $D/home/gauguin/.zsh_history 2>&1 | head -6
echo "=== downloads ==="
sudo ls -la $D/home/gauguin/Downloads | head -8
echo "=== top dirs ==="
sudo du -sh $D/* 2>/dev/null | sort -h | tail -10
echo "=== C free ==="
df -h /mnt/c /mnt/f | tail -3
