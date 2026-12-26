#!/bin/bash
H=192.168.0.46
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o BatchMode=yes root@$H"
OUT=/home/yao14/gauguin/tmp/rootfs-20261226.tar.gz
echo "=== remove stale rootfs.img on device ==="
$SSH 'rm -f /home/gauguin/rootfs.img; sync; df -h / | tail -1; ls -la /home/gauguin/rootfs.img 2>&1 | tail -1'
echo "=== tar stream pull ==="
date
$SSH 'tar -C / --warning=no-file-changed --exclude=./proc --exclude=./sys --exclude=./dev --exclude=./run --exclude=./tmp --exclude=./mnt --exclude=./media --exclude=./lost+found -cpf - . 2>/tmp/tar.err | gzip -1' > $OUT
echo "pull_rc=$?"
date
ls -la $OUT
gzip -t $OUT && echo GZIP_OK
$SSH 'tail -3 /tmp/tar.err 2>/dev/null; rm -f /tmp/tar.err'
echo PULL_ROOTFS_DONE
